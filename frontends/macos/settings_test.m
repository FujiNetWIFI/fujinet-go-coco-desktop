/*
 * settings_test: every pane of the Settings window is laid out cleanly; what applies
 * at once does; changes that wait for the window restart once when it closes;
 * and the controls still work when it is opened again.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#import "SettingsWindow.h"
#import "settings/SettingsChecks.h"

#include <string.h>

static void test(BOOL window, NSString *config, NSString *data, NSString *folder)
{
    cocosession_paths paths;
    memset(&paths, 0, sizeof paths);
    paths.config_dir = config.fileSystemRepresentation;
    paths.data_dir = data.fileSystemRepresentation;
    paths.fujinet_lib = "";
    cocosession *session = cocosession_new(&paths);
    check(session != NULL, @"a session");
    if (!session) return;

    __block int restarts = 0, displays = 0, opened = 0;
    CocoSettingsWindow *settings = [[CocoSettingsWindow alloc] initWithSession:session];
    settings.onRestart = ^{ restarts++; };
    settings.onDisplay = ^{ displays++; };
    settings.onControls = ^(BOOL open) { opened += open; };

    __block int imports = 0;
    settings.onImport = ^(BOOL folder) { imports += folder ? 10 : 1; };
    checkPanes(settings, window, folder, @"coco");
    if (window) {
        [settings showPane:@"Display"];
        check(choose(settings.pane, @"Integer scale") && displays == 1 &&
              cocosession_get_int(session, "aspect_mode", 0) == 2, @"the aspect ratio applies at once");
        check(toggle(settings.pane, @"Smooth scaling") && displays == 2 &&
              cocosession_get_int(session, "smooth_scaling", 0) == 1, @"so does the smoothing");
        [settings showPane:@"Input"];
        check(toggle(settings.pane, @"Analog joystick") &&
              cocosession_get_int(session, "analog_joystick", 1) == 0, @"the analog switch applies at once");
        [settings showPane:@"ROMs"];
        check(shows(settings.pane, @"Not imported"), @"a missing ROM says so");
        check(toggle(settings.pane, @"Import\u2026") &&
              toggle(settings.pane, @"Import a Folder\u2026") && imports == 11, @"both Import buttons ask");
        [settings.window close];
        check(restarts == 0, @"what applies at once restarts nothing");

        [settings showPane:@"FujiNet"];
        check(toggle(settings.pane, @"Use external FujiNet") && restarts == 0,
              @"nothing restarts while the window is open");
        [settings.window close];
        check(restarts == 1, @"closing restarts once");
        [settings showPane:@"Input"];
        check(toggle(settings.pane, @"Open Controllers") && opened == 1,
              @"the Input pane works after the window was closed");
        [settings.window close];
        check(restarts == 1, @"closing with nothing to apply restarts nothing");
    }
    cocosession_free(session);
}

int main(int argc, const char *argv[])
{
    return settingsTestMain(argc, argv, test);
}
