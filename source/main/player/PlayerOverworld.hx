package main.player;

import flixel.FlxG;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.FlxSprite;
import flixel.util.FlxDirectionFlags;

class PlayerOverworld extends FlxSprite
{
    var walkSpeed:Float = 300;
    var runningSpeed:Float = 540;
    var playerScale:Float = 3;
    var playerFrameSpeed:Float = 5;
    var speed:Float = 0;
    var state:PlayState;

    public var inputUP:Bool = false;
    public var inputDOWN:Bool = false;
	public var inputLEFT:Bool = false;
    public var inputRIGHT:Bool = false;
    public var inputRUN:Bool = false;
    var isMoving:Bool = false;

    public var lastFacing:FlxDirectionFlags = DOWN;
    var currentDirection:String = "DOWN";

    public function new(state:PlayState)
    {
        FlxG.mouse.visible = false;
        super(x, y);

        this.state = state;


        frames = FlxAtlasFrames.fromSparrow(AssetPaths.player_ow_sprites__png, AssetPaths.player_ow_sprites__xml);
        animation.addByNames("idleUP", ["player_ow_up01"]);
        animation.addByNames("idleDOWN", ["player_ow_down01"]);
        animation.addByNames("idleLEFT", ["player_ow_left01"]);
        animation.addByNames("idleRIGHT", ["player_ow_right01"]);

        animation.addByPrefix("walkUP", "player_ow_up", playerFrameSpeed, true);
        animation.addByPrefix("walkDOWN", "player_ow_down", playerFrameSpeed, true);
        animation.addByPrefix("walkLEFT", "player_ow_left", playerFrameSpeed, true);
        animation.addByPrefix("walkRIGHT", "player_ow_right", playerFrameSpeed, true);

        animation.play("idleDOWN");

        this.scale.set(playerScale, playerScale);
        updateHitbox();

        setSize(50, 50);
        offset.set(-15, 25);
        
        immovable = true;



    }

    override public function update(elapsed:Float):Void
    {
        inputUP = FlxG.keys.anyPressed([UP, W]);
        inputDOWN = FlxG.keys.anyPressed([DOWN, S]);
        inputLEFT = FlxG.keys.anyPressed([LEFT, A]);
        inputRIGHT = FlxG.keys.anyPressed([RIGHT, D]);
        inputRUN = FlxG.keys.pressed.SHIFT;

        speed = inputRUN ? runningSpeed : walkSpeed;

        var curFrameRate:Int = inputRUN ? 8 : 6;
        animation.getByName("walkUP").frameRate = curFrameRate;
        animation.getByName("walkDOWN").frameRate = curFrameRate;
        animation.getByName("walkLEFT").frameRate = curFrameRate;
        animation.getByName("walkRIGHT").frameRate = curFrameRate;

        updateInputs();

        super.update(elapsed);
    }

    function updateInputs():Void
    {
        if (state.isOnDialogue)
        {
            velocity.set(0, 0);
            animation.play("idle" + currentDirection);
            return;
        }
        if (!active || !alive || !exists) return;

        var deltaX:Float = 0;
        var deltaY:Float = 0;

        if (inputUP) deltaY -= 1;
        if (inputDOWN) deltaY += 1;
        if (inputLEFT) deltaX -= 1;
        if (inputRIGHT) deltaX += 1;

        if (FlxG.keys.anyJustPressed([UP, W])) { currentDirection = "UP"; lastFacing = UP; }
        else if (FlxG.keys.anyJustPressed([DOWN, S])) { currentDirection = "DOWN"; lastFacing = DOWN; }
        else if (FlxG.keys.anyJustPressed([LEFT, A])) { currentDirection = "LEFT"; lastFacing = LEFT; }
        else if (FlxG.keys.anyJustPressed([RIGHT, D])) { currentDirection = "RIGHT"; lastFacing = RIGHT; }

        if (deltaX != 0 || deltaY != 0)
        {
            if (currentDirection == "UP" && !inputUP) currentDirection = deltaY > 0 ? "DOWN" : (deltaX < 0 ? "LEFT" : "RIGHT");
            else if (currentDirection == "DOWN" && !inputDOWN) currentDirection = deltaY < 0 ? "UP" : (deltaX < 0 ? "LEFT" : "RIGHT");
            else if (currentDirection == "LEFT" && !inputLEFT) currentDirection = deltaX > 0 ? "RIGHT" : (deltaY < 0 ? "UP" : "DOWN");
            else if (currentDirection == "RIGHT" && !inputRIGHT) currentDirection = deltaX < 0 ? "LEFT" : (deltaY < 0 ? "UP" : "DOWN");
        }

        velocity.x = deltaX * speed;
        velocity.y = deltaY * speed;

        if (deltaX != 0 || deltaY != 0)
        {
            animation.play("walk" + currentDirection);
        }
        else
        {
            animation.play("idle" + currentDirection);
        }
    }
}