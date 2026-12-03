// SPDX-License-Identifier: GPL-3.0-or-later
#import "MTOPHIDThermometer.h"
#import <IOKit/hidsystem/IOHIDEventSystemClient.h>
#import <IOKit/hidsystem/IOHIDServiceClient.h>
#include <math.h>
#include "nvtop/time.h"

// Apple exposes these event functions in IOKit without public SDK declarations.
// A missing symbol or sensor disables only this fallback.
typedef struct __IOHIDEvent *HIDEventRef;
extern IOHIDEventSystemClientRef IOHIDEventSystemClientCreate(CFAllocatorRef) __attribute__((weak_import));
extern void IOHIDEventSystemClientSetMatching(IOHIDEventSystemClientRef, CFDictionaryRef) __attribute__((weak_import));
extern HIDEventRef IOHIDServiceClientCopyEvent(IOHIDServiceClientRef, uint32_t, HIDEventRef, uint32_t)
    __attribute__((weak_import));
extern double IOHIDEventGetFloatValue(HIDEventRef, uint32_t) __attribute__((weak_import));

@implementation MTOPHIDThermometer {
  IOHIDEventSystemClientRef _client;
  NSMutableArray *_sensors;
  nvtop_time _lastRead;
  BOOL _attempted;
  BOOL _valid;
  unsigned _celsius;
}

- (instancetype)init {
  self = [super init];
  if (!self)
    return nil;
  if (!IOHIDEventSystemClientCreate || !IOHIDEventSystemClientSetMatching ||
      !IOHIDServiceClientCopyEvent || !IOHIDEventGetFloatValue ||
      !(_client = IOHIDEventSystemClientCreate(kCFAllocatorDefault))) {
    [self release];
    return nil;
  }

  @autoreleasepool {
    NSDictionary *matching = @{@"PrimaryUsagePage": @0xff00, @"PrimaryUsage": @5};
    IOHIDEventSystemClientSetMatching(_client, (CFDictionaryRef)matching);
    NSArray *services = (NSArray *)IOHIDEventSystemClientCopyServices(_client);
    _sensors = [[NSMutableArray alloc] init];
    for (id service in services) {
      id name = (id)IOHIDServiceClientCopyProperty((IOHIDServiceClientRef)service, CFSTR("Product"));
      if ([name isKindOfClass:[NSString class]] && [name hasPrefix:@"GPU MTR Temp Sensor"])
        [_sensors addObject:service];
      [name release];
    }
    [services release];
  }
  if (![_sensors count]) {
    [self release];
    return nil;
  }
  return self;
}

- (BOOL)readCelsius:(unsigned *)temperature {
  nvtop_time now;
  nvtop_get_current_time(&now);
  if (!_attempted || nvtop_difftime_u64(_lastRead, now) >= UINT64_C(1000000000)) {
    _attempted = YES;
    _lastRead = now;
    const uint32_t temperatureEvent = 15;
    double total = 0;
    unsigned count = 0;
    for (id sensor in _sensors) {
      HIDEventRef event = IOHIDServiceClientCopyEvent((IOHIDServiceClientRef)sensor, temperatureEvent, NULL, 0);
      if (!event)
        continue;
      double value = IOHIDEventGetFloatValue(event, temperatureEvent << 16);
      CFRelease(event);
      if (isfinite(value) && value > 0 && value <= 150) {
        total += value;
        ++count;
      }
    }
    _valid = count > 0;
    if (_valid)
      _celsius = (unsigned)lround(total / count);
  }
  if (_valid)
    *temperature = _celsius;
  return _valid;
}

- (void)dealloc {
  [_sensors release];
  if (_client)
    CFRelease(_client);
  [super dealloc];
}
@end
