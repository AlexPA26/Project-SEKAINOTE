package main.battle;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class TensionBar extends FlxSpriteGroup
{
    public var currentTP:Float = 0;
    public var maxTP:Float = 100;

    var bg:FlxSprite;
    var fillBar:FlxSprite;
    var fillBarDeco:FlxSprite;
    var sprite:FlxSprite;
    var tpText:FlxText;
    var timer:Float = 0.25;

    var offsetPosX:Int = 50;
    var offsetPosXY:Int = 50;
    var barHeight:Float = 300;
    var barWidth:Float = 30;

    public function new(?state:Dynamic)
    {
        super(0, 0);
        scrollFactor.set(0, 0);

        var startBgX = (0 - offsetPosX);
        var startY = (offsetPosX * 2.5) - offsetPosXY;

        // Background dark bar
        bg = new FlxSprite(startBgX, startY);
        bg.makeGraphic(Std.int(barWidth), 300, 0xFF420000);
        bg.scrollFactor.set(0, 0);
        add(bg);


        fillBar = new FlxSprite(startBgX, startY);
        fillBar.makeGraphic(Std.int(barWidth), 1, 0xFFFFC35A);
        fillBar.origin.set(0, 0);
        fillBar.scrollFactor.set(0, 0);
        add(fillBar);

        
        fillBarDeco = new FlxSprite(startBgX, startY);
        fillBarDeco.makeGraphic(Std.int(barWidth), 3, 0xFFFFF1DA);
        fillBarDeco.origin.set(0, 0);
        fillBarDeco.scrollFactor.set(0, 0);
        add(fillBarDeco);

        sprite = new FlxSprite((0 - offsetPosX * 2), startY);
        sprite.loadGraphic(AssetPaths.tensionBar__png, false);
        sprite.scrollFactor.set(0, 0);
        add(sprite);

        tpText = new FlxText((0 - offsetPosX * 2), (offsetPosX * 2.5) - offsetPosXY + 95, 100, "0", 34);
        tpText.setFormat(AssetPaths.deltarune__otf, 34, FlxColor.WHITE, CENTER);
        tpText.textField.wordWrap = false;
        tpText.scrollFactor.set(0, 0);
        add(tpText);

        updateVisuals();
    }

    public function addTP(amount:Float):Void
    {
        currentTP += amount;
        if (currentTP > maxTP) currentTP = maxTP;
        updateVisuals();
    }

    public function useTP(cost:Float):Bool
    {
        if (currentTP >= cost)
        {
            currentTP -= cost;
            updateVisuals();
            return true;
        }
        return false;
    }

    public function getTP():Float
    {
        return currentTP;
    }

    public function updateVisuals():Void
    {
        var percent:Float = (maxTP > 0) ? (currentTP / maxTP) : 0;
        if (percent > 1.0) percent = 1.0;
        if (percent < 0.0) percent = 0.0;

        var targetFillHeight:Float = barHeight * percent;
        if (targetFillHeight < 1) targetFillHeight = 1;

        fillBar.scale.set(1, targetFillHeight);
        fillBar.y = bg.y + barHeight - targetFillHeight;

        fillBarDeco.y = fillBar.y;
        
        fillBarDeco.visible = (currentTP > 0);

        if (currentTP >= maxTP)
        {
            fillBar.color = 0xFFFFFF83;
            if (tpText != null)
            {
                tpText.text = "MAX";
                tpText.color = FlxColor.YELLOW;
            }
        }
        else
        {
            fillBar.color = 0xFFFFC35A;
            if (tpText != null)
            {
                tpText.text = Std.string(Std.int(currentTP));
                tpText.color = FlxColor.WHITE;
            }
        }
    }

    public function appear():Void
    {
        var targetSpriteX:Float = (offsetPosX / 2); // 25
        var targetBgX:Float = (offsetPosX * 1.5);
        var targetY:Float = (offsetPosX * 2.5) - offsetPosXY; // 75

        FlxTween.tween(sprite, {x: targetSpriteX, y: targetY}, timer, {ease: FlxEase.quadInOut});
        FlxTween.tween(bg, {x: targetBgX, y: targetY}, timer, {ease: FlxEase.quadInOut});
        FlxTween.tween(fillBar, {x: targetBgX}, timer, {ease: FlxEase.quadInOut});
        FlxTween.tween(fillBarDeco, {x: targetBgX}, timer, {ease: FlxEase.quadInOut});
        FlxTween.tween(tpText, {x: targetSpriteX - 25, y: targetY + 95}, timer,
        {
            ease: FlxEase.quadInOut,
            onUpdate: function(_) { updateVisuals(); }
        });
    }

    public function end():Void
    {
        var startBgX:Float = (0 - offsetPosX);
        var startSpriteX:Float = (0 - offsetPosX * 2);
        var startY:Float = (offsetPosX * 2.5) - offsetPosXY;

        FlxTween.tween(sprite, {x: startSpriteX, y: startY}, timer * 2,
        {
            ease: FlxEase.quadIn,
            onComplete: function(_)
            {
                if (sprite != null) { sprite.destroy(); sprite = null; }
            }
        });

        FlxTween.tween(bg, {x: startBgX, y: startY}, timer * 2,
        {
            ease: FlxEase.quadIn,
            onComplete: function(_)
            {
                if (bg != null) { bg.destroy(); bg = null; }
            }
        });

        FlxTween.tween(fillBar, {x: startBgX}, timer * 2,
        {
            ease: FlxEase.quadIn,
            onComplete: function(_)
            {
                if (fillBar != null) { fillBar.destroy(); fillBar = null; }
            }
        });

        FlxTween.tween(fillBarDeco, {x: startBgX}, timer * 2,
        {
            ease: FlxEase.quadIn,
            onComplete: function(_)
            {
                if (fillBarDeco != null) { fillBarDeco.destroy(); fillBarDeco = null; }
            }
        });

        FlxTween.tween(tpText, {x: startSpriteX}, timer * 2,
        {
            ease: FlxEase.quadIn,
            onComplete: function(_)
            {
                if (tpText != null) { tpText.destroy(); tpText = null; }
            }
        });
    }
}