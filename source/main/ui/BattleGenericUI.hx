package main.ui;

import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.group.FlxSpriteGroup;

class BattleGenericUI extends FlxGroup
{
    public var box:FlxSprite;
    
    // Group container for all 3 boxes
    public var playerBoxesGroup:FlxSpriteGroup;

    // Individual box references kept for character specific updates (e.g., HP/Name)
    public var player1box:FlxSprite;
    public var player2box:FlxSprite;
    public var player3box:FlxSprite;
    var playerboxYoffset:Int = 53;

    var timer:Float = 0.35;
    var targetY:Float;

    public function new(?state:Dynamic)
    {
        super();

        targetY = FlxG.height - 177;

        playerBoxesGroup = new FlxSpriteGroup(0, FlxG.height);
        playerBoxesGroup.scrollFactor.set(0, 0);

        player1box = new FlxSprite(0, 0);
        player1box.loadGraphic(AssetPaths.battle_ui_empty__png, false);
        playerBoxesGroup.add(player1box);

        player2box = new FlxSprite(320, 0);
        player2box.loadGraphic(AssetPaths.battle_ui_empty__png, false);
        playerBoxesGroup.add(player2box);

        player3box = new FlxSprite(640, 0);
        player3box.loadGraphic(AssetPaths.battle_ui_empty__png, false);
        playerBoxesGroup.add(player3box);

        box = new FlxSprite(0, FlxG.height);
        box.loadGraphic(AssetPaths.battle_ui_box__png, false);
        box.scrollFactor.set(0, 0);
    }

    public function appear():Void
    {
        FlxTween.tween(box, { y: targetY }, timer, { ease: FlxEase.quadInOut });
        FlxTween.tween(playerBoxesGroup, { y: targetY - playerboxYoffset }, timer, { ease: FlxEase.quadInOut });
    }

    public function end():Void
    {
        FlxTween.tween(playerBoxesGroup, { y: FlxG.height }, timer * 2, { ease: FlxEase.quadIn });
        
        FlxTween.tween(box, { y: FlxG.height }, timer * 2,
        {
            ease: FlxEase.quadIn,
            onComplete: function(tween:FlxTween)
            {
                destroy();
            }
        });
    }

    public function setBoxesAlpha(alphaValue:Float):Void
    {
        playerBoxesGroup.alpha = alphaValue;
    }
}