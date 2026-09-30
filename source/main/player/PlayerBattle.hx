package main.player;

import flixel.tweens.FlxTween;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.FlxG;
import flixel.FlxSprite;

class PlayerBattle extends FlxSprite
{

    static final FPS_INTRO:Float = 12;
    static final FPS_IDLE:Float = 8;    
    static final FPS_ACT:Float = 4;    
    static final FPS_STARTACT:Float = 12;
    static final FPS_VICTORY:Float = 10;
    static final FPS_DEFEND:Float = 12;


    var playerScale:Float = 3;
    var introTimer:Float = 0.35;
    var animOffsets:Map<String, Array<Float>> = new Map();
    public var onAttackFinish:Void->Void;
    var teamOffsetY:Int = (-200);

    static inline var IDLE_OFFSET_X:Float = -75;
    static inline var IDLE_OFFSET_Y:Float = -71;

    public function new(state:PlayState, teamNumber:Int, x:Float, y:Float)
    {
        if (!FlxG.mouse.visible) FlxG.mouse.visible;

        switch (teamNumber)
        {
            case 1: teamOffsetY = (-180);
            case 2: teamOffsetY = (-220);
            case 3: teamOffsetY = (-260);

            default: teamOffsetY = (-200);
        }

        super(x, y);

        frames = FlxAtlasFrames.fromSparrow(AssetPaths.player_bt_sprites__png, AssetPaths.player_bt_sprites__xml);

        animation.addByPrefix("introBattle", "player_bt_start_", FPS_INTRO, false);
        animation.addByPrefix("idleBattle", "player_bt_idle_", FPS_IDLE, true);
        animation.addByPrefix("actReady", "player_bt_actready_", FPS_ACT, true);
        animation.addByPrefix("startAct", "player_bt_act_", FPS_STARTACT, false);
        animation.addByPrefix("endAct", "player_bt_actend_", (FPS_STARTACT / 2), false);
        animation.addByPrefix("attack", "player_bt_attack_", FPS_STARTACT, false);
        animation.addByPrefix("defend", "player_bt_defend_", FPS_DEFEND, false);
        animation.addByPrefix("item", "player_bt_item_", FPS_STARTACT, false);
        animation.addByPrefix("victory", "player_bt_victory_", FPS_VICTORY, false);

        animation.addByNames("attackReady", ["player_bt_attackready_0"], 0, false);
        animation.addByNames("itemReady", ["player_bt_itemready_0"], 0, false);
        animation.addByNames("hurt", ["player_bt_hurt_0"], 0, false);
        animation.addByNames("down", ["player_bt_defeat_0"], 0, false);


        addOffset("introBattle", 0, 0);
        addOffset("idleBattle", -75, -71);
        addOffset("attackReady", -75, -56);
        addOffset("attack", -75, -56);
        addOffset("actReady", -55, -56);
        addOffset("startAct", -55, -56);
        addOffset("endAct", -55, -56);
        addOffset("hurt", -65, -56);
        addOffset("itemReady", -55, -56);
        addOffset("defend", -75, -65);
        addOffset("down", -55, -56);
        addOffset("victory", -81, -74);

        animation.onFinish.add(function(name:String)
        {
            if (name == "introBattle" || name == "attack")
            {
                playAnim("idleBattle");
                if (name == "attack" && onAttackFinish != null)
                {
                    var cb = onAttackFinish;
                    onAttackFinish = null;
                    cb();
                }
            }
        });

        animation.play("introBattle");

        this.scale.set(playerScale, playerScale);
        updateHitbox();
        immovable = true;

        FlxTween.tween(this, { x: (FlxG.width / 6), y: FlxG.height / 2 + teamOffsetY}, introTimer);


    }

    public function addOffset(animName:String, x:Float = 0, y:Float = 0):Void
    {
        animOffsets.set(animName, [x, y]);
    }

    public function playAnim(animName:String, force:Bool = false, reversed:Bool = false, frame:Int = 0):Void
    {
        animation.play(animName, force, reversed, frame);

        if (animOffsets.exists(animName))
        {
            var offsets = animOffsets.get(animName);
            offset.set(offsets[0], offsets[1]);
        }
        else
        {
            offset.set(0, 0);
        }
    }
}