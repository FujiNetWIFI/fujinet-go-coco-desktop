/*
 * CocoSettingsWindow -- see SettingsWindow.h.
 *
 * Same keys and defaults as the other frontends' Preferences, so a machine
 * configured in one comes up the same in another. The machine itself, its TV
 * input and its artifact colours are in the menus. The picture, the analog
 * joystick and the joystick a gamepad drives apply at once; audio, gamepads
 * and FujiNet on or off restart the session when the window closes.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#import "SettingsWindow.h"

#import "help/HelpWindow.h"

FUJI_SETTINGS_STORE(store, cocosession);
FUJI_SETTINGS_PADS(pads, cocosession);
FUJI_SETTINGS_ROMS(roms, cocosession);

@implementation CocoSettingsWindow {
    cocosession *_session;
}

+ (NSArray<NSString *> *)paneNames
{
    return @[ @"Display", @"Audio", @"Input", @"FujiNet", @"ROMs" ];
}

- (instancetype)initWithSession:(cocosession *)session
{
    self = [super initWithSession:session store:&store pads:&pads];
    if (!self) return nil;
    _session = session;
    return self;
}

- (NSButton *)helpButton { return CocoHelpButton(nil); }
- (void)setHelpContext:(NSString *)context { CocoSetHelpContext(self.window, context); }
- (void)resetBindings { cocosession_bindings_reset(_session); }

- (void)set:(NSString *)key value:(int)value
{
    if ([key isEqual:@"analog_joystick"]) cocosession_set_analog(_session, value);
    else [super set:key value:value];
}

- (NSView *)buildDisplayPane
{
    FujiSettingsForm *form = [self form];
    [self addAspects:@[ @"TV (4:3)", @"Square pixels", @"Integer scale" ]
                 key:@"aspect_mode" smooth:@"smooth_scaling" into:form];
    [form addNote:@"These apply at once."];
    return form;
}

- (NSView *)buildInputPane
{
    FujiSettingsForm *form = [self form];
    [form addLabel:nil control:[self box:@"Enable gamepads" key:@"enable_gamepad" fallback:1]];
    [form addNote:@"Restarts the session when this window closes."];
    [form beginGroup];
    [self addPads:@[ @"Automatic", @"Right joystick", @"Left joystick" ] label:@"Drives the" into:form];
    [form addLabel:nil control:[self box:@"Analog joystick" key:@"analog_joystick" fallback:1]];
    [form addNote:@"A gamepad's left stick moves the joystick in proportion. Off, it is an "
                  @"eight-way switch."];
    [form addNote:@"These apply at once."];
    [form beginGroup];
    [self addControlsInto:form];
    return form;
}

- (NSView *)buildRomsPane
{
    FujiSettingsForm *form = [self form];
    [self addRoms:&roms path:cocosession_roms_path(_session) into:form];
    return form;
}

- (NSView *)buildPane:(NSString *)name
{
    if ([name isEqual:@"Display"]) return [self buildDisplayPane];
    if ([name isEqual:@"Audio"]) return [self audioPaneWithVolume:NO];
    if ([name isEqual:@"Input"]) return [self buildInputPane];
    if ([name isEqual:@"FujiNet"]) return [self fujiNetPane:@"127.0.0.1:65504"];
    return [self buildRomsPane];
}
@end
