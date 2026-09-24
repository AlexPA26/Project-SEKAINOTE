package main.battle.effects;

import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;

class DamageText extends FlxText
{
    public function new(centerX:Float, startY:Float, textValue:String, textColor:FlxColor = FlxColor.WHITE)
    {
        // Initialize with standard settings
        super(centerX, startY, 0, textValue, 28);
        
        // Deltarune style: White text with a thick black outline
        setFormat(AssetPaths.deltarune__otf, 28, textColor, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
        borderSize = 2;
        scrollFactor.set(0, 0); // Ignore camera shakes
        
        // Offset X so the center of the text aligns perfectly with the provided centerX
        x -= width / 2;

        // The animation: Float up by 40 pixels and fade to 0 alpha over 1.0 second
        FlxTween.tween(this, { y: y - 40, alpha: 0 }, 1.0, {
            ease: FlxEase.cubeOut,
            onComplete: function(_) {
                destroy(); // Safely wipe from memory when finished
            }
        });
    }
}