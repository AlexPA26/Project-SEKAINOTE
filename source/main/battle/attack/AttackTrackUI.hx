package main.battle.attack;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.util.FlxColor;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import main.battle.attack.DamageCurve.HitEvaluation;

class AttackTrackUI extends FlxSpriteGroup
{
    public var characterId:String;
    public var isFinished:Bool = false;
    public var hasStarted:Bool = false;
    
    var speed:Float = 80.0; // 80 pixels per second to the left
    var startDelay:Float = 0.0;
    var delayTimer:Float = 0.0;

    var charIcon:FlxSprite;
    var hintSprite:FlxSprite;
    var trailSprite:FlxSprite;
    var targetSprite:FlxSprite;
    var pointSprite:FlxSprite;
    var dividerLine:FlxSprite;

    var targetX:Float = 135;
    public var onHit:HitEvaluation->Void;

    public function new(characterId:String, trackIndex:Int, startDelay:Float = 0.0, speed:Float = 80.0)
    {
        // Position each track neatly inside the battle box area
        var baseY:Float = (FlxG.height - 172) + (trackIndex * 46);
        super(0, baseY);
        
        this.characterId = characterId;
        this.startDelay = startDelay;
        this.speed = speed;
        scrollFactor.set(0, 0);

        var charColor:FlxColor = getCharacterColor(characterId);

        // 1. Thin divider line above track
        dividerLine = new FlxSprite(0, 0);
        dividerLine.makeGraphic(FlxG.width, 2, 0xFF0033CC);
        dividerLine.scrollFactor.set(0, 0);
        add(dividerLine);

        // 2. Character Icon on far left
        charIcon = new FlxSprite(14, 6);
        setupCharacterIcon(characterId);
        charIcon.scrollFactor.set(0, 0);
        add(charIcon);

        // 3. "PRESS" Hint next to character icon
        hintSprite = new FlxSprite(65, 12);
        hintSprite.loadGraphic(AssetPaths.hit_hint__png);
        hintSprite.scrollFactor.set(0, 0);
        add(hintSprite);

        // 4. Target & Trail Box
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

        // 5. Hit Point starting at (FlxG.width / 2) + 100
        var spawnX:Float = (FlxG.width / 2) + 100;
        pointSprite = new FlxSprite(spawnX, 4);
        pointSprite.loadGraphic(AssetPaths.hit_point__png);
        pointSprite.visible = (startDelay <= 0);
        pointSprite.scrollFactor.set(0, 0);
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
            default: 0xFF00E5FF; // Kris Cyan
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
            }
            else
            {
                return;
            }
        }

        // Move hit point leftward at speed
        pointSprite.x -= speed * elapsed;

        var signedDist:Float = pointSprite.x - targetX;

        // Auto-miss if point traveled more than 50px past the target
        if (signedDist < -50.0)
        {
            finishAttack({
                isMiss: true,
                damagePercent: 0.0,
                distance: Math.abs(signedDist),
                isLate: true
            });
            return;
        }

        // Check for player input (Z or ENTER)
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

        // Visual flash / fade on hit
        if (!evaluation.isMiss)
        {
            FlxTween.color(targetSprite, 0.2, FlxColor.WHITE, getCharacterColor(characterId));
            FlxTween.tween(pointSprite, { alpha: 0 }, 0.25);
        }
        else
        {
            FlxTween.tween(pointSprite, { alpha: 0 }, 0.15);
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
}
