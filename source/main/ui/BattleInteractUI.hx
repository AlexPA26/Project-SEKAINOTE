package main.ui;

import main.battle.BattleState;
import main.battle.BattleSubState;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.group.FlxSpriteGroup;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxRect;

class BattleInteractUI extends FlxSpriteGroup
{
    static final MENU_VOL:Float = 0.75;
    
    public var state:BattleState = MENU_SELECT;
    public var selectDown:FlxSprite;
    public var selectActive:FlxSprite;

    var hpbarWidth:Int = 120;
    var hpbarHeight:Int = 15;

    var offsetBarX:Int = 187;
    var offsetBarY:Int = 37;
    
    public var statsGroup:FlxSpriteGroup;
    public var charIcon:FlxSprite;
    public var nameSprite:FlxSprite;
    
    public var baseY:Float = 490;
    public var popOffset:Float = 60;
    public var tweenDuration:Float = 0.25;

    public var isActive:Bool = false;
    public var characterID:String;

    // Command Menu Variables
    public var actionGroup:FlxSpriteGroup;
    public var actionIcons:Array<FlxSprite>;
    public var actionTexts:Array<FlxSprite>;
    public var actionTypes:Array<String>;
    public var selectedActionIndex:Int = 0;

    public var hpBg:FlxSprite;
    public var hpFill:FlxSprite;
    public var hpValTxt:FlxText;

    public var onSelect:Int->Void;

    public function new(playerIndex:Int = 1, charID:String = "kris")
    {
        super();
        this.characterID = charID;
        scrollFactor.set(0, 0);

        var offsetX:Float = (playerIndex - 1) * 320;

        var graphicDown = getBoxGraphicDown(playerIndex);
        var graphicActive = getBoxGraphicActive(playerIndex);

        selectActive = new FlxSprite(offsetX, baseY);
        selectActive.loadGraphic(graphicActive, false);
        selectActive.scrollFactor.set(0, 0);
        selectActive.visible = false;

        selectDown = new FlxSprite(offsetX, baseY);
        selectDown.loadGraphic(graphicDown, false);
        selectDown.scrollFactor.set(0, 0);
        selectDown.visible = false;
        
        add(selectDown);
        add(selectActive);

        // --- COMMAND MENU BUTTONS ---
        actionGroup = new FlxSpriteGroup(offsetX, baseY);
        actionGroup.scrollFactor.set(0, 0);
        actionGroup.visible = false;
        actionIcons = [];
        actionTexts = [];

        actionTypes = getActionTypes(charID);
        actionButtonInit();
        
        add(actionGroup);

        // --- STATS HUD GROUP ---
        statsGroup = new FlxSpriteGroup(offsetX, FlxG.height);
        statsGroup.scrollFactor.set(0, 0);

        setupCharIcon(charID);
        statsGroup.add(charIcon);

        nameSprite = new FlxSprite(75, 30);
        nameSprite.loadGraphic(getNameGraphicAsset(charID), false);
        statsGroup.add(nameSprite);
        
        var hpTxt = new FlxText(160, 30, 0, "HP", 14);
        hpTxt.setFormat("assets/fonts/deltarune.otf", 14, FlxColor.WHITE);

        var charColor:FlxColor = switch (charID)
        {
            case "susie": 0xFFFF33CC;
            case "ralsei": 0xFF00FF44;
            default: 0xFF00E5FF;
        };

        hpBg = new FlxSprite(offsetBarX, offsetBarY).makeGraphic(hpbarWidth, hpbarHeight, 0xFF800000);
        hpFill = new FlxSprite(offsetBarX, offsetBarY).makeGraphic(hpbarWidth, hpbarHeight, charColor);

        hpValTxt = new FlxText(offsetBarX + 5, offsetBarY - 28, hpbarWidth, " / ", 18);
        hpValTxt.setFormat("assets/fonts/deltarune.otf", 18, FlxColor.WHITE, RIGHT);

        statsGroup.add(hpTxt);
        statsGroup.add(hpBg);
        statsGroup.add(hpFill);
        statsGroup.add(hpValTxt);
        
        add(statsGroup);
    }

    public function updateHP(current:Int, max:Int):Void
    {
        var ratio:Float = (max > 0) ? (current / max) : 0;
        if (ratio < 0) ratio = 0;
        if (ratio > 1) ratio = 1;

        var fillW:Int = Math.round(hpbarWidth * ratio);

        if (current <= 0 || fillW <= 0)
        {
            hpFill.visible = false;
        }
        else
        {
            hpFill.visible = true;
            var charColor:FlxColor = switch (characterID)
            {
                case "susie": 0xFFFF33CC;
                case "ralsei": 0xFF00FF44;
                default: 0xFF00E5FF;
            };
            hpFill.makeGraphic(fillW, hpbarHeight, charColor);
        }

        if (hpValTxt != null)
        {
            hpValTxt.text = current + "/" + max;
            if (current <= 0)
            {
                hpValTxt.color = FlxColor.RED;
                if (charIcon != null) charIcon.animation.play("faint");
            }
            else
            {
                hpValTxt.color = FlxColor.WHITE;
                if (charIcon != null && charIcon.animation.name == "faint") charIcon.animation.play("normal");
            }
        }
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        var maxBottom:Float = 548; 

        if (selectActive != null && selectActive.visible)
        {
            var visibleHeight:Float = 543 - selectActive.y;
            if (visibleHeight > 60) visibleHeight = 60;
            if (visibleHeight < 0) visibleHeight = 0;
            selectActive.clipRect = new FlxRect(0, 0, 320, visibleHeight);
        }

        if (actionGroup != null && actionGroup.visible)
        {
            var iconScale:Float = 1.5;
            var textScale:Float = 1.5 + (1.5 / 12); // ~1.625

            for (i in 0...actionIcons.length)
            {
                var icon = actionIcons[i];
                var iconWorldY = actionGroup.y + 10;
                var maxIconH = (maxBottom - iconWorldY) / iconScale;
                if (maxIconH > 26) maxIconH = 26;
                if (maxIconH < 0) maxIconH = 0;
                icon.clipRect = new FlxRect(0, 0, 31, maxIconH);

                var text = actionTexts[i];
                var textWorldY = actionGroup.y + 50;
                var maxTextH = (maxBottom - textWorldY) / textScale;
                if (maxTextH > 5) maxTextH = 5;
                if (maxTextH < 0) maxTextH = 0;
                text.clipRect = new FlxRect(0, 0, 31, maxTextH);
            }
        }

        if (isActive && state == MENU_SELECT)
        {
            if (FlxG.keys.justPressed.LEFT)
            {
                changeSelection(-1);
                FlxG.sound.play(AssetPaths.menu_select__ogg, MENU_VOL, false);
            }
            else if (FlxG.keys.justPressed.RIGHT || FlxG.keys.justPressed.TAB)
            {
                changeSelection(1);
                FlxG.sound.play(AssetPaths.menu_select__ogg, MENU_VOL, false);
            }
        }

        if (isActive && (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER))
        {
            if (state == MENU_SELECT)
            {
                FlxG.sound.play(AssetPaths.menu_select__ogg, MENU_VOL, false);
                
                if (onSelect != null) onSelect(selectedActionIndex);
            }
        }
    }
    function getActionTypes(charID:String):Array<String>
    {
        switch (charID)
        {
            case "kris": return ["b_attack", "b_act", "b_item", "b_spare", "b_defend"];
            default: return ["b_attack", "b_magic", "b_item", "b_spare", "b_defend"];
        }
    }

    function getTextFrameIndex(actionType:String):Int
    {
        switch (actionType)
        {
            case "b_attack": return 0;
            case "b_act":    return 1;
            case "b_magic":  return 2;
            case "b_item":   return 3;
            case "b_spare":  return 4;
            case "b_defend": return 5;
            default:         return 6;
        }
    }

    function actionButtonInit():Void
    {
        for (i in 0...actionTypes.length)
        {
            var bbuttons = new FlxSprite(20 + (i * 58), 10);
            var posX = 23 + (i * 58);
            var scale:Float = 1.5;

            bbuttons.loadGraphic(AssetPaths.battle_buttons__png, true, 31, 26, false);
            bbuttons.animation.add("b_attack_n", [0], 0, false);
            bbuttons.animation.add("b_attack_t", [6], 0, false);

            bbuttons.animation.add("b_act_n", [1], 0, false);
            bbuttons.animation.add("b_act_t", [7], 0, false);

            bbuttons.animation.add("b_magic_n", [2], 0, false);
            bbuttons.animation.add("b_magic_t", [8], 0, false);

            bbuttons.animation.add("b_item_n", [3], 0, false);
            bbuttons.animation.add("b_item_t", [9], 0, false);

            bbuttons.animation.add("b_spare_n", [4], 0, false);
            bbuttons.animation.add("b_spare_t", [10], 0, false);

            bbuttons.animation.add("b_defend_n", [5], 0, false);
            bbuttons.animation.add("b_defend_t", [11], 0, false);

            bbuttons.scale.set(scale, scale);
            bbuttons.updateHitbox();

            actionGroup.add(bbuttons);
            actionIcons.push(bbuttons);

            var btext = new FlxSprite(posX, 50);
            btext.loadGraphic(AssetPaths.battle_buttons_text__png, true, 31, 5, false);
            
            var textFrame = getTextFrameIndex(actionTypes[i]);
            btext.animation.add("label", [textFrame], 0, false);
            btext.animation.play("label");

            btext.scale.set(scale + (scale / 12), scale + (scale / 12));
            btext.updateHitbox();
            btext.visible = false;

            actionGroup.add(btext);
            actionTexts.push(btext);
        }

        updateButtonStates();
    }

    public function updateButtonStates():Void
    {
        for (i in 0...actionIcons.length)
        {
            var prefix = actionTypes[i];
            
            if (isActive && i == selectedActionIndex)
            {
                actionIcons[i].animation.play(prefix + "_t");
                actionTexts[i].visible = true;
            }
            else
            {
                actionIcons[i].animation.play(prefix + "_n");
                actionTexts[i].visible = false;
            }
        }
    }

    function getNameGraphicAsset(charID:String):String
    {
        switch (charID)
        {
            case "susie": return AssetPaths.kris_name__png; 
            case "ralsei": return AssetPaths.kris_name__png; 
            default: return AssetPaths.kris_name__png;
        }
    }

    function getBoxGraphicDown(index:Int):String
    {
        switch (index)
        {
            case 2: return AssetPaths.player1_sel01__png; 
            case 3: return AssetPaths.player1_sel01__png; 
            default: return AssetPaths.player1_sel01__png;
        }
    }

    function getBoxGraphicActive(index:Int):String
    {
        switch (index)
        {
            case 2: return AssetPaths.player1_sel02__png; 
            case 3: return AssetPaths.player1_sel02__png; 
            default: return AssetPaths.player1_sel02__png;
        }
    }

    function setupCharIcon(charID:String):Void
    {
        var iconScale:Float = 1.5;
        var iconOffset:Int = 20;

        charIcon = new FlxSprite(iconOffset, iconOffset);
        charIcon.scale.set(iconScale, iconScale);

        switch (charID)
        {
            case "susie": charIcon.frames = FlxAtlasFrames.fromSparrow(AssetPaths.iconkris_atlas__png, AssetPaths.iconkris_atlas__xml);
            case "ralsei": charIcon.frames = FlxAtlasFrames.fromSparrow(AssetPaths.iconkris_atlas__png, AssetPaths.iconkris_atlas__xml);
            default: charIcon.frames = FlxAtlasFrames.fromSparrow(AssetPaths.iconkris_atlas__png, AssetPaths.iconkris_atlas__xml);
        }

        charIcon.updateHitbox();

        charIcon.animation.addByNames("normal", ["icon_head_normal"]);
        charIcon.animation.addByNames("attack", ["icon_head_attack"]);
        charIcon.animation.addByNames("act", ["icon_head_act"]);
        charIcon.animation.addByNames("item", ["icon_head_item"]);
        charIcon.animation.addByNames("defend", ["icon_head_defend"]);
        charIcon.animation.addByNames("faint", ["icon_head_faint"]);
        charIcon.animation.addByNames("sleep", ["icon_head_sleep"]);

        charIcon.animation.play("normal");
    }

    function changeSelection(change:Int):Void
    {
        selectedActionIndex += change;
        
        if (selectedActionIndex < 0) selectedActionIndex = actionIcons.length - 1;
        if (selectedActionIndex >= actionIcons.length) selectedActionIndex = 0;
        
        updateButtonStates();
    }

    public function onBattleStateChanged(newState:BattleState):Void
    {
        state = newState;

        switch (newState)
        {
            case MENU_SELECT, FIGHT_SELECT, FIGHT_TARGET, ACT_SELECT, ACT_TARGET, MAGIC_SELECT, MAGIC_TARGET, ITEM_SELECT, DEFEND_SELECT, SPARE_SELECT:
                if (isActive)
                {
                    actionGroup.visible = true;
                    updateButtonStates();
                }
                else
                {
                    actionGroup.visible = false;
                }

            default:
                actionGroup.visible = false;
        }
    }

    public function appear():Void
    {
        selectDown.y = baseY;
        selectActive.y = baseY;
        selectDown.visible = false;
        selectActive.visible = false;
        
        actionGroup.y = baseY + 60; 
        actionGroup.visible = false;

        selectedActionIndex = 0;
        updateButtonStates();

        FlxTween.tween(statsGroup, { y: baseY - 7 }, 0.35, { ease: FlxEase.quadInOut });
    }

    public function setActive(active:Bool):Void
    {
        isActive = active;
        FlxTween.cancelTweensOf(selectActive);
        FlxTween.cancelTweensOf(statsGroup);
        FlxTween.cancelTweensOf(actionGroup); 

        updateButtonStates();

        if (active)
        {
            selectDown.y = baseY;
            selectDown.visible = true;
            selectActive.visible = true;
            
            actionGroup.y = baseY + 60;
            actionGroup.visible = true;

            updateButtonStates();
            
            FlxTween.tween(actionGroup, { y: baseY }, tweenDuration, { ease: FlxEase.quadOut });
            FlxTween.tween(selectActive, { y: baseY - (popOffset - 5)}, tweenDuration, { ease: FlxEase.quadOut });
            FlxTween.tween(statsGroup, { y: baseY - popOffset }, tweenDuration, { ease: FlxEase.quadOut });
        }
        else
        {
            if (selectActive.visible)
            {
                FlxTween.tween(selectActive, { y: baseY }, tweenDuration,
                {
                    ease: FlxEase.quadIn,
                    onComplete: function(_)
                    {
                        selectActive.visible = false;
                        selectDown.visible = false;
                    }
                });

                FlxTween.tween(actionGroup, { y: (baseY + 60) }, tweenDuration,
                {
                    ease: FlxEase.quadIn,
                    onComplete: function(_)
                    {
                        actionGroup.visible = false;
                    }
                });

                FlxTween.tween(statsGroup, { y: baseY - 7 }, tweenDuration, { ease: FlxEase.quadIn });
            }
            else
            {
                selectActive.y = baseY;
                selectActive.visible = false;
                selectDown.visible = false;
                
                actionGroup.y = baseY + 60;
                actionGroup.visible = false;
                
                FlxTween.tween(statsGroup, { y: baseY - 7 }, tweenDuration, { ease: FlxEase.quadIn });
            }
        }
    }

    public function end():Void
    {
        FlxTween.cancelTweensOf(selectActive);
        FlxTween.cancelTweensOf(selectDown);
        FlxTween.cancelTweensOf(statsGroup);
        FlxTween.cancelTweensOf(actionGroup); 

        FlxTween.tween(actionGroup, { y: FlxG.height }, 0.35, { ease: FlxEase.quadIn });
        FlxTween.tween(selectActive, { y: FlxG.height }, 0.35, { ease: FlxEase.quadIn });
        FlxTween.tween(statsGroup, { y: FlxG.height }, 0.35, { ease: FlxEase.quadIn });
        FlxTween.tween(selectDown, { y: FlxG.height }, 0.35, 
        {
            ease: FlxEase.quadIn, 
            onComplete: function(_) { destroy(); } 
        });
    }
}