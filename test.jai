main :: ()
{
    log("Box3d Test!");

    log("Creating world...");
    worldDef := b3DefaultWorldDef();
    worldDef.gravity = .{0, -10, 0};
    world := b3CreateWorld(*worldDef);

    log("Creating ground body...");
    groundBodyDef := b3DefaultBodyDef();
    groundBodyDef.position = .{0, -10, 0};
    groundBody := b3CreateBody(world, *groundBodyDef);

    log("Creating ground shape...");
    groundBox := b3MakeBoxHull(50, 10, 50);
    groundShapeDef := b3DefaultShapeDef();
    b3CreateHullShape(groundBody, *groundShapeDef, *groundBox.base);

    log("Creating dynamic body...");
    bodyDef := b3DefaultBodyDef();
    bodyDef.type = .dynamicBody;
    bodyDef.position = .{0, 4, 0};
    body := b3CreateBody(world, *bodyDef);

    log("Creating dynamic shape...");
    box := b3MakeCubeHull(1);
    shapeDef := b3DefaultShapeDef();
    shapeDef.density = 1;
    shapeDef.baseMaterial.friction = 0.3;
    b3CreateHullShape(body, *shapeDef, *box.base);

    pos_to_string :: (pos: b3Vec3) -> string {
        return tprint("(%, %, %)", pos.x, pos.y, pos.z);
    };

    quat_to_string :: (quat: b3Quat) -> string {
        return tprint("(%, %, %, %)", quat.v.x, quat.v.y, quat.v.z, quat.s);
    };

    pos := b3Body_GetPosition(body);
    rot := b3Body_GetRotation(body);
    
    log("Initial position: %", pos_to_string(pos));
    log("Initial rotation: %", quat_to_string(rot));

    log("Simulating world for 2 seconds at 60 steps per second...");
    TIME_STEP: float32 = 1.0 / 60.0;
    SUB_STEPS: s32 = 4;

    timeSinceLastStep: float64 = 0.0;
    timeSinceBegin:    float64 = 0.0;
    last := current_time_monotonic();
    while (timeSinceBegin < 2.0) 
    {
        now := current_time_monotonic();
        deltaTime := to_float64_seconds(now - last);
        last = now;

        timeSinceLastStep += deltaTime;
        timeSinceBegin    += deltaTime;

        if (timeSinceLastStep >= TIME_STEP) {
            b3World_Step(world, TIME_STEP, SUB_STEPS);
            timeSinceLastStep -= TIME_STEP;

            pos := b3Body_GetPosition(body);
            rot := b3Body_GetRotation(body);

            log("(%) Position: %", formatFloat(timeSinceBegin, width = 1, trailing_width = 1, zero_removal = .NO), pos_to_string(pos));
            log("(%) Rotation: %", formatFloat(timeSinceBegin, width = 1, trailing_width = 1, zero_removal = .NO), quat_to_string(rot));
        }

        sleep_milliseconds(1);
    }

    log("Done! Destroying world...");
    b3DestroyWorld(world);
}

#load "windows.jai";

#import "Basic";
