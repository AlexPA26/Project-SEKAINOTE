package main.battle.effects;

import flixel.graphics.frames.FlxAtlasFrames;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.effects.particles.FlxEmitter;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

class HitEffect extends FlxGroup
{
    public function new(centerX:Float, centerY:Float, damagePercent:Float = 1.0)
    {
        super();

        // TODO: SPRITES HIT FOLDER DELTARUNE

        var flash = new FlxSprite(0, 0);
        flash.makeGraphic(1, 1, FlxColor.WHITE);
        flash.scale.set(FlxG.width, FlxG.height);
        flash.updateHitbox();
        flash.scrollFactor.set(0, 0);
        flash.alpha = 0.15;
        add(flash);

        FlxTween.tween(flash, {alpha: 0}, 0.25,
        {
            onComplete: function(_) {
                flash.destroy();
            }
        });

        var krisEffect = new FlxSprite(centerX, centerY);
        var scaleEffect:Float = 4;
        var frameEffect:Int = 8;

        krisEffect.frames = FlxAtlasFrames.fromSparrow(AssetPaths.kris_attack_effect__png, AssetPaths.kris_attack_effect__xml);
        krisEffect.animation.addByPrefix("slash", "kris_attack_effect_", frameEffect, false);
        krisEffect.animation.play("slash");
        krisEffect.scale.set(scaleEffect, scaleEffect);
        add(krisEffect);


    }
}