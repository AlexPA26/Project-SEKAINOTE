package main.battle;

import main.battle.EnemyStats.EnemyData;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.tweens.FlxTween;
import flixel.graphics.frames.FlxAtlasFrames;
import haxe.Json;
import openfl.Assets;

class EnemyBattle extends FlxSprite
{
    public var data:EnemyData;
    var introTimer:Float = 0.35;
    var enemyScale:Float = 3;

    public function new(x:Float, y:Float, id:String, teamNumber:Int)
    {
        super(x, y);

        var rawJson:String = Assets.getText("assets/data/enemies/" + id + ".json");
        data = Json.parse(rawJson);

        var texPath = "assets/images/battle/enemies/" + id + "_dummy.png";
        var xmlPath = "assets/images/battle/enemies/" + id + "_dummy.xml";
        frames = FlxAtlasFrames.fromSparrow(texPath, xmlPath);

        animation.addByPrefix("idleBattle", id + "_idle_", 8, true);
        animation.play("idleBattle");

        scale.set(enemyScale, enemyScale);
        updateHitbox();

        var targetX = (FlxG.width * 0.72);
        var targetY = (FlxG.height / 2) - 200 + (teamNumber * 50);

        FlxTween.tween(this, { x: targetX, y: targetY }, introTimer);
    }
}