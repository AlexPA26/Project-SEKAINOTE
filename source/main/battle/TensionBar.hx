package main.battle;

import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.util.FlxColor;

class TensionBar extends FlxSpriteGroup
{
    var state:PlayState;
    var bg:FlxSprite;
    var sprite:FlxSprite;
    var timer:Float = 0.25;

    var offsetPosX:Int = 50;
    var offsetPosXY:Int = 50;

    public function new(state:PlayState)
    {
        super(x, y);

        bg = new FlxSprite((0 - offsetPosX), (offsetPosX * 2.5) - offsetPosXY);
        bg.makeGraphic(30, 300, 0xFF420000);
        add(bg);

        sprite = new FlxSprite((0 - offsetPosX * 2), (offsetPosX * 2.5) - offsetPosXY);
        sprite.loadGraphic(AssetPaths.tensionBar__png, false);
        add(sprite);
    }

    public function appear():Void
    {
        FlxTween.tween(sprite, {x: (offsetPosX / 2), y: (offsetPosX * 2.5) - offsetPosXY }, timer, { ease: FlxEase.quadInOut } );
        FlxTween.tween(bg, {x: offsetPosX + (offsetPosX / 2), y: (offsetPosX * 2.5) - offsetPosXY }, timer, { ease: FlxEase.quadInOut } );
    }

    public function end():Void
    {
        FlxTween.tween(sprite, { x: (0 - offsetPosX * 2),  y: (offsetPosX * 2.5) - offsetPosXY }, timer + timer,
        {
            ease: FlxEase.quadIn,
            onComplete: function(tween:FlxTween)
            {
                if (sprite != null)
                {
                    sprite.destroy();
                    sprite = null;
                }
            }
        });

        FlxTween.tween(bg, { x: (0 - offsetPosX),  y: (offsetPosX * 2.5) - offsetPosXY }, timer + timer,
        {
            ease: FlxEase.quadIn,
            onComplete: function(tween:FlxTween)
            {
                if (bg != null)
                {
                    bg.destroy();
                    bg = null;
                }
            }
        });
    }
}