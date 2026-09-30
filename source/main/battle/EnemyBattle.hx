package main.battle;

import flixel.util.FlxTimer;
import main.battle.EnemyStats.EnemyData;
import main.battle.data.StatModifier;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.graphics.frames.FlxAtlasFrames;
import haxe.Json;
import openfl.Assets;

class EnemyBattle extends FlxSprite
{
    public var data:EnemyData;
    public var enemyId:String;
    public var battleState:BattleState = BattleState.MENU_SELECT;
    
    // Authoritative runtime stats
    public var currentHp:Int;
    public var maxHp:Int;
    public var mercy:Float = 0.0; // 0 to 100 percentage
    
    public var interactedThisTurn:Bool = false;
    public var totalTurns:Int = 0;
    public var attacksUsed:Array<String> = [];
    public var modifiers:Array<StatModifier> = [];
    
    public var targetX:Float;
    public var targetY:Float;

    var introTimer:Float = 0.35;
    var enemyScale:Float = 3;
    var hurtTween:FlxTween;

    public function new(x:Float, y:Float, id:String, teamNumber:Int)
    {
        super(x, y);
        this.enemyId = id;

        var rawJson:String = Assets.getText("assets/data/enemies/" + id + ".json");
        data = Json.parse(rawJson);

        // Initialize authoritative stats from JSON data
        maxHp = data.stats.health > 0 ? data.stats.health : 100;
        currentHp = maxHp;
        mercy = 0.0;

        trace("Starting new battle with: " + id + " (HP: " + currentHp + "/" + maxHp + ")");

        var texPath = "assets/images/battle/enemies/regular/" + id + ".png";
        var xmlPath = "assets/images/battle/enemies/xml/" + id + ".xml";
        frames = FlxAtlasFrames.fromSparrow(texPath, xmlPath);

        animation.addByPrefix("idleBattle", id + "_idle_", 8, true);
        animation.addByNames("hurt", [id + "_hurt_0"], 0, false);
        animation.play("idleBattle");

        scale.set(enemyScale, enemyScale);
        updateHitbox();

        targetX = (FlxG.width * 0.72);
        targetY = (FlxG.height / 2) - 200 + (teamNumber * 50);

        FlxTween.tween(this, { x: targetX, y: targetY }, introTimer);
    }

    public function takeDamage(amount:Int):Void
    {
        currentHp -= amount;
        if (currentHp <= 0)
        {
            currentHp = 0;

            new FlxTimer().start(0.35, function(timer:FlxTimer)
            {
                velocity.x = 1400;
                animation.play("hurt", true);
                flipX = true;
                FlxG.sound.play(AssetPaths.enemy_flee__ogg, 0.85, false);
                
                trace("Enemy " + enemyId + " defeated!");
            });
        }
    }

    public function playHurt(duration:Float = 1.0, ?onComplete:Void->Void):Void
    {
        animation.play("hurt");

        if (hurtTween != null) hurtTween.cancel();

        var shakeAmount:Float = 8.0;
        var startX:Float = targetX;
        var elapsedHurt:Float = 0.0;
        
        // Fast horizontal oscillation for ~duration seconds
        hurtTween = FlxTween.num(0, duration, duration,
        {
            onUpdate: function(t:FlxTween)
            {
                var progress:Float = t.percent;
                var currentShake:Float = shakeAmount * (1.0 - progress);
                x = startX + Math.sin(t.percent * duration * 40.0) * currentShake;
            },
            onComplete: function(_)
            {
                x = startX;
                animation.play("idleBattle");
                hurtTween = null;
                if (onComplete != null) onComplete();
            }
        });
    }

    public function isDefeated():Bool
    {
        return currentHp <= 0;
    }
}