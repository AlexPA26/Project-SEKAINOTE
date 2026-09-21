package main.battle;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

typedef ActData =
{
    var id:String;
    var name:String;
    var tp_cost:Int;
    var description:String;
    var dialogues:Array<String>;
    var useCount:Int;
}

class BattleActUI extends FlxSpriteGroup
{
    static inline var FONT_SIZE:Int = 34;
    static final MENU_VOL:Float = 0.75;
    public var acts:Array<ActData> = [];
    public var selectedIndex:Int = 0;

    var soulCursor:FlxSprite;
    var actTexts:Array<FlxText> = [];
    var descText:FlxText;
    var tpText:FlxText;

    var soulScale:Float = 1.5;

    public var onSelect:ActData->Void;

    public function new(enemyActsData:Dynamic)
    {
        super();
        scrollFactor.set(0, 0);

        var actsArray:Array<Dynamic> = cast enemyActsData;

        for (act in actsArray)
        {
            var textArray:Array<String> = [];

            if (Reflect.hasField(act, "check_text")) 
            {
                textArray.push(Reflect.field(act, "check_text"));
            }

            var idx = 2;
            while (Reflect.hasField(act, "check_text_" + idx))
            {
                textArray.push(Reflect.field(act, "check_text_" + idx));
                idx++;
            }

            if (textArray.length == 0) textArray.push("No text provided here!");

            acts.push
            ({
                id: act.id, // Grabbed directly from the new JSON field!
                name: act.name,
                tp_cost: act.tp_cost != null ? act.tp_cost : 0,
                description: act.description,
                dialogues: textArray,
                useCount: 0 
            });
        }
        // 2. Generate 2x2 Grid Layout for Act Names
        var startX:Float = 50;
        var startY:Float = 550;
        var xSpacing:Float = 250;
        var ySpacing:Float = 35;

        for (i in 0...acts.length)
        {
            var col = i % 2;
            var row = Math.floor(i / 2);
            
            var txt = new FlxText(startX + (col * xSpacing), startY + (row * ySpacing), 0, acts[i].name, FONT_SIZE);
            txt.setFormat(AssetPaths.deltarune__otf, FONT_SIZE, FlxColor.WHITE, LEFT);
            add(txt);
            actTexts.push(txt);
        }

        // 3. Right-side Description Text (Gray)
        descText = new FlxText(580, 550, 400, "", FONT_SIZE);
        descText.setFormat(AssetPaths.deltarune__otf, FONT_SIZE, 0xFFAAAAAA, LEFT);
        add(descText);

        // 4. Right-side TP Cost Text (Orange)
        tpText = new FlxText(480, 515, 400, "", FONT_SIZE);
        tpText.setFormat(AssetPaths.deltarune__otf, FONT_SIZE, 0xFFFF9900, LEFT);
        add(tpText);

        // 5. Soul Cursor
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
        // Move soul to the left of the selected text
        var targetText = actTexts[selectedIndex];
        if (targetText != null)
        {
            soulCursor.x = targetText.x - 40;
            soulCursor.y = targetText.y + 20;
        }

        // Update side descriptions
        var currentAct = acts[selectedIndex];
        descText.text = currentAct.description;
        
        if (currentAct.tp_cost > 0)
        {
            tpText.text = "TP COST: " + currentAct.tp_cost + "%";
            tpText.visible = true;
        }
        else
        {
            tpText.visible = false;
        }
    }

    public function handleInput():Void
    {
        var oldIndex = selectedIndex;

        if (FlxG.keys.justPressed.RIGHT && selectedIndex % 2 == 0 && selectedIndex + 1 < acts.length) selectedIndex++;
        else if (FlxG.keys.justPressed.LEFT && selectedIndex % 2 == 1) selectedIndex--;
        else if (FlxG.keys.justPressed.DOWN && selectedIndex + 2 < acts.length) selectedIndex += 2;
        else if (FlxG.keys.justPressed.UP && selectedIndex - 2 >= 0) selectedIndex -= 2;

        if (selectedIndex != oldIndex)
        {
            FlxG.sound.play(AssetPaths.menu_select__ogg, MENU_VOL, false);
            updateSelection();
        }

        if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER)
        {
            FlxG.sound.play(AssetPaths.menu_select__ogg, MENU_VOL, false);
            if (onSelect != null) onSelect(acts[selectedIndex]);
        }
    }
}