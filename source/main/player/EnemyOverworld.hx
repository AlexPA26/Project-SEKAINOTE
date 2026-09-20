package main.player;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;

class EnemyOverworld extends FlxSprite
{
    public var enemyID:String;
    var player:PlayerOverworld;

    public function new(x:Float, y:Float, id:String)
    {
        super(x, y);
        this.enemyID = id;

        var texPath = "assets/images/battle/enemies/" + id + "_dummy.png";
        var xmlPath = "assets/images/battle/enemies/" + id + "_dummy.xml";
        
        frames = FlxAtlasFrames.fromSparrow(texPath, xmlPath);
        animation.addByPrefix("idle", id + "_overworld_", 5, true);
        animation.play("idle");
        
        scale.set(3, 3);
        updateHitbox();
        immovable = true;
    }

    // override public function update(elapsed:Float):Void
    // {
    //     // if (!player.active)
    //     // {
    //     //     this.active = false;
    //     // }
    // }
}