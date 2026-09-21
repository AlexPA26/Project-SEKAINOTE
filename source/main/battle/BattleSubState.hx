package main.battle;

import flixel.tweens.FlxEase;
import flixel.FlxG;
import flixel.FlxSubState;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import main.player.*;
import main.ui.*;
import main.sound.BattleSoundManager;

class BattleSubState extends FlxSubState
{
    static final MENU_VOL:Float = 0.75;
    static final CANCEL_VOL:Float = 0.75;

    public var state:BattleState;
    var justChangedState:Bool = false; 

    var overworldPlayer:PlayerOverworld;
    var overworldEnemy:EnemyOverworld;

    var battleBG:NormalBattleBG;
    var playerBattle:PlayerBattle;
    var activeEnemyBattle:EnemyBattle;

    var battleBox:BattleGenericUI;
    var battleInfo:BattleInfoText;
    var battleMusic:BattleSoundManager;
    var tensionBar:TensionBar;

    var turnLogic:BattleTurnLogic;
    var interactUIs:Array<BattleInteractUI>;
    var fadeDuration:Float = 0.5;
    var isUISpawned:Bool = false;

    var activeParty:Array<String> = ["kris"];

    var actUI:BattleActUI;
    var targetUI:BattleTargetUI;
    var pulseTween:FlxTween;

    public function new(player:PlayerOverworld, enemy:EnemyOverworld)
    {
        super();
        this.overworldPlayer = player;
        this.overworldEnemy = enemy;
    }

    override public function create():Void
    {
        super.create();
        overworldPlayer.visible = false;
        
        var battleType:String = "jevil";
        
        battleBG = new NormalBattleBG(battleType);
        add(battleBG);
        battleBG.fadeIn(1.0);

        playerBattle = new PlayerBattle(null, 1, overworldPlayer.x, overworldPlayer.y);
        add(playerBattle);

        activeEnemyBattle = new EnemyBattle(overworldEnemy.x, overworldEnemy.y, overworldEnemy.enemyID, 1);
        add(activeEnemyBattle);

        add(new IntroBattleEffect());

        battleMusic = new BattleSoundManager(battleType, 1, function() { spawnUI(); });
        new FlxTimer().start(0.35, function(_) { spawnUI(); });
    }

    function spawnUI():Void
    {
        if (state == null) state = MENU_SELECT;

        if (isUISpawned) return;
        isUISpawned = true;

        battleBox = new BattleGenericUI();
        add(battleBox.playerBoxesGroup);
        add(battleBox.box);
        battleBox.appear();

        turnLogic = new BattleTurnLogic();
        interactUIs = [];

        for (i in 0...activeParty.length)
        {
            var ui = new BattleInteractUI(i + 1, activeParty[i]);
            add(ui);
            ui.appear();
            interactUIs.push(ui);

            ui.onSelect = function(actionIndex:Int)
            {
                if (battleInfo != null) battleInfo.visible = false; 
                handleActionSelection(actionIndex);
            };
        }

        changeTurn(1);

        var parsedIntroText = "* " + activeEnemyBattle.data.introText;
        battleInfo = new BattleInfoText(50, 550, parsedIntroText, function() {});
        add(battleInfo);

        tensionBar = new TensionBar(null);
        add(tensionBar);
        tensionBar.appear();

        // 1. Setup Target UI (Pass an array of active enemy names)
        targetUI = new BattleTargetUI([activeEnemyBattle.data.name]);
        targetUI.visible = false;
        add(targetUI);

        targetUI.onChange = function(enemyIndex:Int)
        {
            startEnemyPulse(enemyIndex); 
        };

        targetUI.onSelect = function(enemyIndex:Int)
        {
            setState(ACT_SELECT); 
        };

        actUI = new BattleActUI(activeEnemyBattle.data.acts);
        actUI.visible = false;
        add(actUI);

        actUI.onSelect = function(selectedAct:BattleActUI.ActData)
        {
            setState(ACTING);
            actUI.visible = false;

            var textIndex = selectedAct.useCount;
            if (textIndex >= selectedAct.dialogues.length) 
            {
                textIndex = selectedAct.dialogues.length - 1;
            }

            battleInfo.displayNewText("* " + selectedAct.dialogues[textIndex], false);
            
            if (selectedAct.useCount == 0)
            {
                // EXAMPLE: Update stats here
                // activeEnemyBattle.currentMercy += selectedAct.mercy_increase;
                // activeEnemyBattle.attack -= selectedAct.attack_decrease;
                trace("First time using " + selectedAct.name + "! Applying stat modifiers.");
            }
            
            selectedAct.useCount++;
        };
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (justChangedState)
        {
            justChangedState = false;
            return;
        }

        // HIERARCHICAL BACK BUTTON
        if (FlxG.keys.justPressed.X || FlxG.keys.justPressed.ESCAPE)
        {
            if (state == ACT_SELECT)
            {
                FlxG.sound.play(AssetPaths.menu_cancel__ogg, CANCEL_VOL, false);
                setState(ACT_TARGET);
                return;
            }
            else if (state != MENU_SELECT && state != ACTING)
            {
                FlxG.sound.play(AssetPaths.menu_cancel__ogg, CANCEL_VOL, false);
                setState(MENU_SELECT);
                if (battleInfo != null) battleInfo.visible = true;
                return; 
            }
        }

        // INPUT ROUTING
        if (state == ACT_TARGET)
        {
            targetUI.handleInput();
        }
        else if (state == ACT_SELECT)
        {
            actUI.handleInput();
        }
        else if (state == ACTING)
        {
            if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER)
            {
                if (!battleInfo.isTyping) 
                {
                    setState(MENU_SELECT);
                    battleInfo.displayNewText("* " + activeEnemyBattle.data.introText);
                }
            }
        }

        else if (state == VICTORY)
        {
            if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER)
            {
                if (!battleInfo.isTyping) 
                {
                    battleInfo.visible = false;
                    endBattle(true);
                }
            }
        }

        if (FlxG.keys.justPressed.ONE) changeTurn(1);
        if (FlxG.keys.justPressed.TWO) changeTurn(2);
        if (FlxG.keys.justPressed.THREE) changeTurn(3);

        if (FlxG.keys.justPressed.B)
        {
            {
                setState(VICTORY);
                battleInfo.displayNewText("* YOU WON!\n* You earned 0 EXP and 0 D$.", false);
            }
        }
    }

    function handleActionSelection(actionIndex:Int):Void
    {
        switch (actionIndex)
        {
            case 0: setState(FIGHT_TARGET);
            case 1: setState(activeParty[turnLogic.numTurn - 1] == "kris" ? ACT_TARGET : MAGIC_TARGET);
            case 2: setState(ITEM_SELECT);
            case 3: setState(DEFEND_SELECT);
            case 4: setState(SPARE_SELECT); // Can be changed to SPARE_TARGET later
        }
    }

    function startEnemyPulse(index:Int):Void
    {
        stopEnemyPulse();
        
        if (activeEnemyBattle != null)
        {
            // Store the tween inside pulseTween
            pulseTween = FlxTween.num(0, 255, 0.5, {type: PINGPONG, ease: FlxEase.sineInOut}, function(val:Float)
            {
                activeEnemyBattle.setColorTransform(1, 1, 1, 1, val, val, val, 0);
            });
        }
    }

    function stopEnemyPulse():Void
    {
        if (pulseTween != null)
        {
            pulseTween.cancel();
            pulseTween = null;
        }

        if (activeEnemyBattle != null)
        {
            activeEnemyBattle.setColorTransform();
        }
    }

    public function setState(newState:BattleState):Void
    {
        var oldState = state;
        state = newState;
        justChangedState = true;

        var isEnemyFocused = (state == ACT_TARGET || state == FIGHT_TARGET || state == MAGIC_TARGET || state == ACT_SELECT);
        var wasEnemyFocused = (oldState == ACT_TARGET || oldState == FIGHT_TARGET || oldState == MAGIC_TARGET || oldState == ACT_SELECT);

        if (isEnemyFocused && !wasEnemyFocused) startEnemyPulse(targetUI.selectedIndex);
        else if (!isEnemyFocused && wasEnemyFocused) stopEnemyPulse();

        if (playerBattle != null)
        {
            switch (state)
            {
                case MENU_SELECT:
                    playerBattle.playAnim("idleBattle");

                case FIGHT_SELECT, FIGHT_TARGET:
                    playerBattle.playAnim("attackReady");

                case ACT_TARGET, ACT_SELECT:
                    playerBattle.playAnim("actReady");

                case ACTING:
                    playerBattle.playAnim("startAct");

                case ITEM_SELECT:
                    playerBattle.playAnim("itemReady");

                case DEFEND_SELECT:
                    playerBattle.playAnim("defend");

                case SPARE_SELECT:
                    playerBattle.playAnim("actReady");

                case PLAYER_DOWN:
                    playerBattle.playAnim("down");

                case VICTORY:
                    playerBattle.playAnim("victory");
                default:
            }
        }

        if (battleInfo != null && state != MENU_SELECT && state != ACTING)
        {
            battleInfo.visible = false;
        }

        if (targetUI != null) targetUI.visible = (state == ACT_TARGET || state == FIGHT_TARGET || state == MAGIC_TARGET);
        if (actUI != null) actUI.visible = (state == ACT_SELECT);

        if (interactUIs != null && interactUIs.length >= turnLogic.numTurn)
        {
            interactUIs[turnLogic.numTurn - 1].onBattleStateChanged(state);
        }
    }

    function changeTurn(playerIndex:Int):Void
    {
        turnLogic.setTurn(playerIndex);
        
        for (i in 0...interactUIs.length)
        {
            interactUIs[i].setActive((i + 1) == playerIndex);
        }
    }

    public function endBattle(isDefeatedOrSpared:Bool = true):Void
    {
        if (battleMusic != null) battleMusic.destroy();
        if (FlxG.sound.music != null) FlxG.sound.music.fadeOut(1.0, function(_) { FlxG.sound.music.stop(); });

        if (activeEnemyBattle != null) FlxTween.tween(activeEnemyBattle, {alpha: 0}, 1.0);
        if (battleBox != null) battleBox.end();
        if (tensionBar != null) tensionBar.end();
        if (battleInfo != null) FlxTween.tween(battleInfo, {alpha: 0}, fadeDuration);

        for (ui in interactUIs) ui.end();

        FlxTween.tween(playerBattle, {x: overworldPlayer.x - 25, y: overworldPlayer.y - 90}, 1.0,
        {
            onComplete: function(tween:FlxTween)
            {
                playerBattle.visible = false;
                overworldPlayer.visible = true;

                if (isDefeatedOrSpared) overworldEnemy.kill();
                else overworldEnemy.x += 100;

                battleBG.fadeOut(fadeDuration);
                new FlxTimer().start(fadeDuration, function(_) { close(); });
            }
        });
    }
}