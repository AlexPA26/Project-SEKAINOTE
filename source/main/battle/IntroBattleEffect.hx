package main.battle;

import flixel.tweens.FlxTween;
import flixel.FlxG;
import flixel.util.FlxColor;
import flixel.FlxSprite;

class IntroBattleEffect extends FlxSprite
{
    var flash:FlxSprite;

    public function new()
    {
        super();

        makeGraphic(1, 1, FlxColor.WHITE);
        scale.set(FlxG.width, FlxG.height);
        updateHitbox();
        scrollFactor.set(0, 0);
        alpha = 0.75;

        FlxTween.tween(this, {alpha: 0}, 0.5,
        {
            onComplete: function(_)
            {
                destroy();
            }
        });
    }
}