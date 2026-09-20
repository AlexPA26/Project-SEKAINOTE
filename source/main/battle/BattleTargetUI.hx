package main.battle;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class BattleTargetUI extends FlxSpriteGroup
{
    static inline var FONT_SIZE:Int = 34;
    public var selectedIndex:Int = 0;
    
    var soulCursor:FlxSprite;
    var targetTexts:Array<FlxText> = [];
    
    public var onSelect:Int->Void;
    public var onChange:Int->Void;

    public function new(enemyNames:Array<String>)
    {
        super();
        scrollFactor.set(0, 0);

        var startX:Float = 100;
        var startY:Float = 550;
        var ySpacing:Float = 40;

        var soulScale:Float = 1.85;

        for (i in 0...enemyNames.length)
        {
            var txt = new FlxText(startX, startY + (i * ySpacing), 0, "* " + enemyNames[i], FONT_SIZE);
            txt.setFormat(AssetPaths.deltarune__otf, FONT_SIZE, FlxColor.WHITE, LEFT);
            add(txt);
            targetTexts.push(txt);
        }

        soulCursor = new FlxSprite(0, 0);
        soulCursor.loadGraphic(AssetPaths.soul__png, true, 20, 16, false);
        soulCursor.animation.add("cursor", [0], 0, false);
        soulCursor.animation.play("cursor");
        soulCursor.scale.set(soulScale, soulScale);
        soulCursor.updateHitbox();
        add(soulCursor);

        updateSelection();
    }

    function updateSelection():Void
    {
        var targetText = targetTexts[selectedIndex];
        if (targetText != null)
        {
            soulCursor.x = targetText.x - 40;
            soulCursor.y = targetText.y + 15;
        }
    }

    public function handleInput():Void
    {
        var oldIndex = selectedIndex;

        if (FlxG.keys.justPressed.DOWN && selectedIndex + 1 < targetTexts.length) selectedIndex++;
        else if (FlxG.keys.justPressed.UP && selectedIndex - 1 >= 0) selectedIndex--;

        if (selectedIndex != oldIndex)
        {
            FlxG.sound.play(AssetPaths.menu_select__ogg, 0.75, false);
            updateSelection();
            if (onChange != null) onChange(selectedIndex);
        }

        if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER)
        {
            FlxG.sound.play(AssetPaths.menu_select__ogg, 0.75, false);
            if (onSelect != null) onSelect(selectedIndex);
        }
    }
}