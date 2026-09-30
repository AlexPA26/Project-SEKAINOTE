package main.battle.attack;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.util.FlxColor;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import main.battle.attack.DamageCurve.HitEvaluation;
import flixel.addons.effects.FlxTrail;

class AttackTrackUI extends FlxSpriteGroup
{
    public var characterId:String;
    public var isFinished:Bool = false;
    public var hasStarted:Bool = false;
    
    var speed:Float = 240.0;
    var startDelay:Float = 0.0;
    var delayTimer:Float = 0.0;

    var charIcon:FlxSprite;
    var hintSprite:FlxSprite;
    var trailSprite:FlxSprite;
    var targetSprite:FlxSprite;
    var pointSprite:FlxSprite;
    var pointTrail:FlxTrail;
    var dividerLine:FlxSprite;

    var targetX:Float = 135;
    public var onHit:HitEvaluation->Void;

    public function new(characterId:String, trackIndex:Int, startDelay:Float = 0.0, speed:Float = 320.0)
    {
        var baseY:Float = (FlxG.height - 172) + (trackIndex * 46);
        super(0, baseY);

        var charOffsetX = 15;
        var charOffsetY = 10;
        
        this.characterId = characterId;
        this.startDelay = startDelay;
        this.speed = speed;
        scrollFactor.set(0, 0);

        var charColor:FlxColor = getCharacterColor(characterId);

        charIcon = new FlxSprite(charOffsetX, charOffsetY + 5);
        setupCharacterIcon(characterId);
        charIcon.scrollFactor.set(0, 0);
        add(charIcon);

        hintSprite = new FlxSprite(80, 12);
        hintSprite.loadGraphic(AssetPaths.hit_hint__png);
        hintSprite.scrollFactor.set(0, 0);
        add(hintSprite);

        targetX = 135;
        
        trailSprite = new FlxSprite(targetX, 4);
        trailSprite.loadGraphic(AssetPaths.hit_trail__png);
        trailSprite.color = charColor;
        trailSprite.scrollFactor.set(0, 0);
        add(trailSprite);

        targetSprite = new FlxSprite(targetX, 4);
        targetSprite.loadGraphic(AssetPaths.hit_target__png);
        targetSprite.color = charColor;
        targetSprite.scrollFactor.set(0, 0);
        add(targetSprite);

        dividerLine = new FlxSprite(0, 60);
        dividerLine.makeGraphic(450, 3, 0xFF0033CC);
        dividerLine.scrollFactor.set(0, 0);
        add(dividerLine);

        var spawnX:Float = (FlxG.width / 2) + 100;
        pointSprite = new FlxSprite(spawnX, 4);
        pointSprite.loadGraphic(AssetPaths.hit_point__png);
        pointSprite.visible = (startDelay <= 0);
        pointSprite.scrollFactor.set(0, 0);

        pointTrail = new FlxTrail(pointSprite, null, 12, 3, 0.2, 0.03);
        pointTrail.visible = (startDelay <= 0);
        pointTrail.scrollFactor.set(0, 0);

        add(pointTrail); 
        add(pointSprite);

        if (startDelay <= 0)
        {
            hasStarted = true;
        }

        trace("Initialized AttackTrackUI for " + characterId + " at y=" + baseY);
    }

    function setupCharacterIcon(charId:String):Void
    {
        charIcon.frames = FlxAtlasFrames.fromSparrow(AssetPaths.iconkris_atlas__png, AssetPaths.iconkris_atlas__xml);
        charIcon.scale.set(1.4, 1.4);
        charIcon.updateHitbox();
        charIcon.animation.addByNames("normal", ["icon_head_normal"]);
        charIcon.animation.play("normal");
    }

    function getCharacterColor(charId:String):FlxColor
    {
        return switch (charId)
        {
            case "susie": 0xFFFF33CC;
            case "ralsei": 0xFF00FF44;
            default: 0xFF00E5FF;
        };
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (isFinished) return;

        // Handle delay for sequential / staggered party attacks
        if (!hasStarted)
        {
            delayTimer += elapsed;
            if (delayTimer >= startDelay)
            {
                hasStarted = true;
                pointSprite.visible = true;
                if (pointTrail != null) pointTrail.visible = true;
            }
            else
            {
                return;
            }
        }

        pointSprite.x -= speed * elapsed;

        var signedDist:Float = pointSprite.x - targetX;

        if (signedDist < -50.0)
        {
            finishAttack
            ({
                isMiss: true,
                damagePercent: 0.0,
                distance: Math.abs(signedDist),
                isLate: true
            });
            return;
        }

        if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER)
        {
            var evaluation = DamageCurve.evaluate(signedDist);
            finishAttack(evaluation);
        }
    }

    function finishAttack(evaluation:HitEvaluation):Void
    {
        if (isFinished) return;
        isFinished = true;

        if (pointTrail != null)
        {
            pointTrail.kill();
        }

        if (!evaluation.isMiss)
        {

            pointSprite.centerOrigin();

            FlxTween.tween(pointSprite, { alpha: 0, "scale.x": 2.5, "scale.y": 2.5 }, 0.25,
            {
                ease: FlxEase.quadOut,
                onComplete: function(_)
                {
                    pointSprite.kill();
                }
            });
        }
        else
        {
            FlxTween.tween(pointSprite, { alpha: 0 }, 0.15, 
            {
                onComplete: function(_)
                {
                    pointSprite.kill();
                }
            });
        }

        if (onHit != null)
        {
            onHit(evaluation);
        }
    }

    public function endTrack(duration:Float = 0.3, ?onComplete:Void->Void):Void
    {
        FlxTween.tween(this, { alpha: 0 }, duration, {
            onComplete: function(_)
            {
                destroy();
                if (onComplete != null) onComplete();
            }
        });
    }

    override public function destroy():Void
    {
        if (pointTrail != null)
        {
            pointTrail.destroy();
            pointTrail = null;
        }
        super.destroy();
    }
}
