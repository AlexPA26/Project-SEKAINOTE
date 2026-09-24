package main.battle;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.ui.FlxBar;
import flixel.util.FlxColor;

class BattleTargetUI extends FlxSpriteGroup
{
    static inline var FONT_SIZE:Int = 30;
    static final MENU_VOL:Float = 0.75;
    
    public var selectedIndex:Int = 0;
    public var enemies:Array<EnemyBattle> = [];
    
    var soulCursor:FlxSprite;
    var targetTexts:Array<FlxText> = [];
    var hpBars:Array<FlxBar> = [];
    var mercyBars:Array<FlxBar> = [];
    
    public var onSelect:Int->Void;
    public var onChange:Int->Void;

    public function new(activeEnemies:Array<EnemyBattle>)
    {
        super();
        this.enemies = activeEnemies;
        scrollFactor.set(0, 0);

        var startX:Float = 80;
        var startY:Float = 550;
        var ySpacing:Float = 42;
        var soulScale:Float = 1.85;

        for (i in 0...enemies.length)
        {
            var enemy = enemies[i];
            var currentY = startY + (i * ySpacing);

            // 1. Enemy Name Text
            var nameStr = (enemy.data != null && enemy.data.name != null) ? enemy.data.name : "Enemy";
            var txt = new FlxText(startX, currentY, 0, "* " + nameStr, FONT_SIZE);
            txt.setFormat(AssetPaths.deltarune__otf, FONT_SIZE, FlxColor.WHITE, LEFT);
            add(txt);
            targetTexts.push(txt);

            // 2. GREEN HP Bar with RED Background
            var hpLabel = new FlxText(startX + 230, currentY + 6, 0, "HP", 14);
            hpLabel.setFormat(AssetPaths.deltarune__otf, 14, FlxColor.WHITE, LEFT);
            add(hpLabel);

            var hpBar = new FlxBar(startX + 260, currentY + 10, LEFT_TO_RIGHT, 140, 16, enemy, "currentHp", 0, enemy.maxHp);
            hpBar.createFilledBar(0xFFFF0000, 0xFF00FF00); // Red background, Green fill
            add(hpBar);
            hpBars.push(hpBar);

            // 3. YELLOW Mercy Bar with DARK ORANGE Background (0% default)
            var mercyLabel = new FlxText(startX + 420, currentY + 6, 0, "%", 14);
            mercyLabel.setFormat(AssetPaths.deltarune__otf, 14, 0xFFFFCC00, LEFT);
            add(mercyLabel);

            var mercyBar = new FlxBar(startX + 445, currentY + 10, LEFT_TO_RIGHT, 140, 16, enemy, "mercy", 0, 100);
            mercyBar.createFilledBar(0xFF8B4500, 0xFFFFFF00); // Dark orange background, Yellow fill
            add(mercyBar);
            mercyBars.push(mercyBar);
        }

        // Soul Cursor
        soulCursor = new FlxSprite(0, 0);
        soulCursor.loadGraphic(AssetPaths.soul__png, true, 20, 16, false);
        soulCursor.animation.add("cursor", [0], 0, false);
        soulCursor.animation.play("cursor");
        soulCursor.scale.set(soulScale, soulScale);
        soulCursor.updateHitbox();
        add(soulCursor);

        updateSelection();
    }

    public function setEnemies(newEnemies:Array<EnemyBattle>):Void
    {
        this.enemies = newEnemies;
    }

    function updateSelection():Void
    {
        if (targetTexts.length == 0) return;
        var targetText = targetTexts[selectedIndex];
        if (targetText != null)
        {
            soulCursor.x = targetText.x - 36;
            soulCursor.y = targetText.y + 12;
        }
    }

    public function handleInput():Void
    {
        var oldIndex = selectedIndex;

        if (FlxG.keys.justPressed.DOWN && selectedIndex + 1 < targetTexts.length) selectedIndex++;
        else if (FlxG.keys.justPressed.UP && selectedIndex - 1 >= 0) selectedIndex--;

        if (selectedIndex != oldIndex)
        {
            FlxG.sound.play(AssetPaths.menu_select__ogg, MENU_VOL, false);
            updateSelection();
            if (onChange != null) onChange(selectedIndex);
        }

        if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER)
        {
            FlxG.sound.play(AssetPaths.menu_select__ogg, MENU_VOL, false);
            if (onSelect != null) onSelect(selectedIndex);
        }
    }
}