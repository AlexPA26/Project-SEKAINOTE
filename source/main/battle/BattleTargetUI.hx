package main.battle;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.ui.FlxBar;
import flixel.util.FlxColor;

class BattleTargetUI extends FlxSpriteGroup
{
    static inline var FONT_SIZE:Int = 34;
    static inline var UI_FONT_SIZE:Int = 18;
    static final MENU_VOL:Float = 0.75;
    
    public var selectedIndex:Int = 0;
    public var enemies:Array<EnemyBattle> = [];
    
    var soulCursor:FlxSprite;
    var targetTexts:Array<FlxText> = [];
    var hpBars:Array<FlxBar> = [];
    var mercyBars:Array<FlxBar> = [];

    // var hpLabel:Array<FlxSprite>;
    // var mercyLabel:Array<FlxSprite>;
    
    public var onSelect:Int->Void;
    public var onChange:Int->Void;

    public function new(activeEnemies:Array<EnemyBattle>)
    {
        super();
        this.enemies = activeEnemies;
        scrollFactor.set(0, 0);

        var startX:Float = 120;
        var startBarX:Float = 380;
        var startY:Float = 560;
        var ySpacing:Float = 42;
        var soulScale:Float = 1.85;

        var barWidth:Int = 123;
        var barHeight:Int = 25;

        for (i in 0...enemies.length)
        {
            var enemy = enemies[i];
            var currentY = startY + (i * ySpacing);

            // 1. Enemy Name Text
            var nameStr = (enemy.data != null && enemy.data.name != null) ? enemy.data.name : "Enemy";
            var txt = new FlxText(startX + 16, currentY - 5, 0, "" + nameStr, FONT_SIZE);
            txt.setFormat(AssetPaths.deltarune__otf, FONT_SIZE, FlxColor.WHITE, LEFT);
            add(txt);
            targetTexts.push(txt);

            // 2. GREEN HP Bar with RED Background


            var hpBar = new FlxBar(startBarX + 260, currentY + 20, LEFT_TO_RIGHT, barWidth, barHeight, enemy, "currentHp", 0, enemy.maxHp);
            hpBar.createFilledBar(0xFFFF0000, 0xFF00FF00);
            add(hpBar);
            hpBars.push(hpBar);

            var hpLabel = new FlxSprite(startBarX + 265, currentY);
            hpLabel.loadGraphic(AssetPaths.hp_label__png, false);
            add(hpLabel);

            // 3. YELLOW Mercy Bar with DARK ORANGE Background (0% default)

            var mercyBar = new FlxBar(startBarX + 425, currentY + 20, LEFT_TO_RIGHT, barWidth, barHeight, enemy, "mercy", 0, 100);
            mercyBar.createFilledBar(0xFFFF712F, 0xFFFFFF00);
            add(mercyBar);
            mercyBars.push(mercyBar);

            var mercyLabel = new FlxSprite(startBarX + 435, currentY);
            mercyLabel.loadGraphic(AssetPaths.mercy_label__png, false);
            add(mercyLabel);
        }

        // Soul Cursor
        soulCursor = new FlxSprite(9, 15);
        soulCursor.loadGraphic(AssetPaths.soul__png, true, 20, 16, false);
        soulCursor.animation.add("cursor", [0], 0, false);
        soulCursor.animation.play("cursor");
        soulCursor.scale.set(soulScale, soulScale);
        soulCursor.updateHitbox();
        soulCursor.x -= 20;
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
            soulCursor.x = targetText.x - 45;
            soulCursor.y = targetText.y + 20;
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