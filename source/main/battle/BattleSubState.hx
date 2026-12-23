package main.battle;

import flixel.FlxSprite;
import flixel.tweens.FlxEase;
import flixel.FlxG;
import flixel.FlxSubState;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import haxe.Json;
import main.player.*;
import main.ui.*;
import main.battle.enemy.*;
import main.sound.BattleSoundManager;
import main.battle.attack.AttackSequence;
import main.battle.data.PartyMemberData;
import main.battle.data.StatModifier;
import openfl.Assets;

class BattleSubState extends FlxSubState
{
    static final MENU_VOL:Float = 0.75;
    static final CANCEL_VOL:Float = 0.75;

    public var state:BattleState;
    var justChangedState:Bool = false;
    var currentTP:TensionBar;

    var overworldPlayer:PlayerOverworld;
    var overworldEnemy:EnemyOverworld;

    var battleBG:NormalBattleBG;
    var playerBattle:PlayerBattle;
    public var activeEnemyBattle:EnemyBattle;

    var battleBox:BattleGenericUI;
    var battleInfo:BattleInfoText;
    var battleMusic:BattleSoundManager;
    var tensionBar:TensionBar;

    var turnLogic:BattleTurnLogic;
    var interactUIs:Array<BattleInteractUI>;
    var fadeDuration:Float = 0.5;
    var isUISpawned:Bool = false;
    var isEndingBattle:Bool = false;

    var activeParty:Array<String> = ["kris"];
    public var partyData:Array<PartyMemberData> = [];
    var currentAttackSequence:AttackSequence;
    var currentEnemyAttack:EnemyAttack;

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
        
        var battleType:String = "normal";
        
        battleBG = new NormalBattleBG(battleType);
        add(battleBG);
        battleBG.fadeIn(1.0);

        playerBattle = new PlayerBattle(null, 1, overworldPlayer.x, overworldPlayer.y);
        add(playerBattle);

        activeEnemyBattle = new EnemyBattle(overworldEnemy.x, overworldEnemy.y, overworldEnemy.enemyID, 1);
        add(activeEnemyBattle);

        partyData = loadPartyData();

        add(new IntroBattleEffect());

        battleMusic = new BattleSoundManager(battleType, 1, function() { spawnUI(); });
        new FlxTimer().start(0.35, function(_) { spawnUI(); });
    }

    function loadPartyData():Array<PartyMemberData>
    {
        var rawJson:String = Assets.getText("assets/data/player.json");
        var data:Dynamic = Json.parse(rawJson);
        var stats:Dynamic = data.stats;

        var health:Int = (stats != null && stats.health != null) ? Std.parseInt(Std.string(stats.health)) : 0;
        var attack:Int = (stats != null && stats.attack != null) ? Std.parseInt(Std.string(stats.attack)) : 0;
        var defense:Int = (stats != null && stats.defense != null) ? Std.parseInt(Std.string(stats.defense)) : 0;

        var members:Array<PartyMemberData> = [];
        for (memberId in activeParty)
        {
            var memberName:String = switch (memberId)
            {
                case "kris": "Kris";
                case "susie": "Susie";
                case "ralsei": "Ralsei";
                default: memberId;
            };
            members.push(new PartyMemberData(memberId, memberName, health, attack, defense));
        }
        return members;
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
        battleInfo = new BattleInfoText(50, 555, parsedIntroText, function() {});
        add(battleInfo);

        tensionBar = new TensionBar(null);
        add(tensionBar);
        tensionBar.appear();

        targetUI = new BattleTargetUI([activeEnemyBattle]);
        targetUI.visible = false;
        add(targetUI);

        targetUI.onChange = function(enemyIndex:Int)
        {
            startEnemyPulse(enemyIndex); 
        };

        targetUI.onSelect = function(enemyIndex:Int)
        {
            if (state == FIGHT_TARGET)
            {
                handlePartyFightTarget(activeEnemyBattle);
            }
            else if (state == ACT_TARGET)
            {
                setState(ACT_SELECT); 
            }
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
                trace("First time using " + selectedAct.name + "! Applying stat modifiers.");
            }
            
            selectedAct.useCount++;
        };

        updatePartyUI();
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (justChangedState)
        {
            justChangedState = false;
            return;
        }

        // Cancel / Back Button (X or ESC) - ONLY allowed in submenu selection states
        if (FlxG.keys.justPressed.X || FlxG.keys.justPressed.ESCAPE)
        {
            if (state == ACT_SELECT)
            {
                FlxG.sound.play(AssetPaths.menu_cancel__ogg, CANCEL_VOL, false);
                setState(ACT_TARGET);
                return;
            }
            else if (state == FIGHT_TARGET || state == ACT_TARGET || state == MAGIC_TARGET || state == ITEM_SELECT || state == DEFEND_SELECT || state == SPARE_SELECT)
            {
                FlxG.sound.play(AssetPaths.menu_cancel__ogg, CANCEL_VOL, false);
                setState(MENU_SELECT);
                if (battleInfo != null) battleInfo.visible = true;
                return; 
            }
        }

        // State-specific Input routing
        if (state == ACT_TARGET || state == FIGHT_TARGET || state == MAGIC_TARGET)
        {
            if (targetUI != null) targetUI.handleInput();
        }
        else if (state == ACT_SELECT)
        {
            if (actUI != null) actUI.handleInput();
        }
        else if (state == ACTING)
        {
            if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER)
            {
                if (battleInfo != null && !battleInfo.isTyping) 
                {
                    startEnemyPhase();
                }
            }
        }
        else if (state == VICTORY)
        {
            if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER)
            {
                if (battleInfo != null && !battleInfo.isTyping) 
                {
                    battleInfo.visible = false;
                    endBattle(true);
                }
            }
        }

        // Manual Turn Switching (Debug) & Debug B Key - ONLY allowed in MENU_SELECT
        if (state == MENU_SELECT)
        {
            if (FlxG.keys.justPressed.ONE) changeTurn(1);

            if (FlxG.keys.justPressed.B)
            {
                setState(VICTORY);
                if (battleInfo != null)
                {
                    battleInfo.displayNewText("* YOU WON!\n* You earned 0 EXP and 0 D$.", false);
                }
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
            case 3: handlePartyDefend();
            case 4: setState(SPARE_SELECT); // Can be changed to SPARE_TARGET later
        }
    }

    function handlePartyDefend():Void
    {
        setState(DEFEND_SELECT);

        var currentMemberIndex = turnLogic.numTurn - 1;
        if (currentMemberIndex < partyData.length && !partyData[currentMemberIndex].isDowned())
        {
            partyData[currentMemberIndex].actionUsed = true;
            partyData[currentMemberIndex].isDefending = true;
        }

        if (!hasPendingPartyActions())
        {
            startEnemyPhase();
        }
        else
        {
            var nextTurn = findNextPendingPartyTurn(currentMemberIndex + 1);
            if (nextTurn > 0) changeTurn(nextTurn);
            setState(MENU_SELECT);
            // Keep the defending pose visible until this member is actually hurt or the turn resets.
            if (playerBattle != null && partyData[currentMemberIndex] != null && partyData[currentMemberIndex].isDefending)
            {
                playerBattle.playAnim("defend", true);
            }
        }
    }

    function startEnemyPulse(index:Int):Void
    {
        stopEnemyPulse();
        
        if (activeEnemyBattle != null)
        {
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

                case ATTACK_SEQUENCE, ATTACK_RESOLVING:

                case ENEMY_PHASE:
                    if (partyData.length > 0 && partyData[0].isDefending)
                    {
                        playerBattle.playAnim("defend");
                    }
                    else
                    {
                        playerBattle.playAnim("idleBattle");
                    }

                case ITEM_SELECT:
                    playerBattle.playAnim("itemReady");

                case DEFEND_SELECT:
                    playerBattle.playAnim("defend");
                    tensionBar.addTP(16);

                case SPARE_SELECT:
                    playerBattle.playAnim("actReady");

                case PLAYER_DOWN:
                    playerBattle.playAnim("down");

                case VICTORY:
                    playerBattle.playAnim("victory");
                default:
            }
        }

        if (battleInfo != null && state != MENU_SELECT && state != ACTING && state != ENEMY_PHASE)
        {
            battleInfo.visible = false;
        }

        if (targetUI != null) targetUI.visible = (state == ACT_TARGET || state == FIGHT_TARGET || state == MAGIC_TARGET);
        if (actUI != null) actUI.visible = (state == ACT_SELECT);

        if (interactUIs != null && interactUIs.length >= turnLogic.numTurn)
        {
            if (state == VICTORY || state == ATTACK_SEQUENCE || state == ATTACK_RESOLVING || state == ACTING || state == ENEMY_PHASE || state == ENEMY_TALK || state == ENEMY_ATTACK)
            {
                // Notify every UI so none of them react to input during sequences
                for (ui in interactUIs) ui.onBattleStateChanged(state);
            }
            else
            {
                interactUIs[turnLogic.numTurn - 1].onBattleStateChanged(state);
            }
        }
    }

    function handlePartyFightTarget(enemy:EnemyBattle):Void
    {
        var currentMemberIndex = turnLogic.numTurn - 1;
        if (currentMemberIndex < partyData.length)
        {
            partyData[currentMemberIndex].actionUsed = true;
        }

        if (!hasPendingPartyActions())
        {
            startPlayerAttackSequence(enemy);
        }
        else
        {
            var nextTurn = findNextPendingPartyTurn(currentMemberIndex + 1);
            if (nextTurn > 0) changeTurn(nextTurn);
            setState(MENU_SELECT);
        }
    }

    function startPlayerAttackSequence(enemy:EnemyBattle):Void
    {
        setState(ATTACK_SEQUENCE);

        if (targetUI != null) targetUI.visible = false;
        if (battleInfo != null) battleInfo.visible = false;
        stopEnemyPulse();

        for (ui in interactUIs)
        {
            ui.setActive(false);
        }

        var attackers:Array<PartyMemberData> = [];
        for (member in partyData)
        {
            if (member.actionUsed && !member.isDowned())
            {
                attackers.push(member);
            }
        }

        currentAttackSequence = new AttackSequence(attackers, enemy, playerBattle, function()
        {
            if (currentAttackSequence != null)
            {
                remove(currentAttackSequence, true);
                currentAttackSequence = null;
            }
            
            if (activeEnemyBattle.isDefeated())
            {
                setState(VICTORY);
                
                var totalXp:Int = 0;
                if (activeEnemyBattle.data != null && activeEnemyBattle.data.stats != null && Reflect.field(activeEnemyBattle.data.stats, "experience") != null)
                {
                    totalXp = Reflect.field(activeEnemyBattle.data.stats, "experience");
                }

                if (battleInfo != null)
                {
                    battleInfo.visible = true;
                    battleInfo.displayNewText("* YOU WON!\n* You earned " + totalXp + " EXP and 50 D$.", false);
                }
            }
            else
            {
                startEnemyPhase();
            }
        });
        
        add(currentAttackSequence);
        members.remove(currentAttackSequence);
        members.push(currentAttackSequence);
    }

    function startEnemyPhase():Void
    {
        setState(ENEMY_PHASE);
        
        if (battleInfo != null) battleInfo.visible = false;
        stopEnemyPulse();

        for (ui in interactUIs)
        {
            ui.setActive(false);
        }

        var validTargets:Array<PartyMemberData> = [];
        for (member in partyData)
        {
            if (!member.isDowned()) validTargets.push(member);
        }

        if (validTargets.length == 0)
        {
            openSubState(new GameOverSubState());
            return;
        }

        var targetIndex = FlxG.random.int(0, validTargets.length - 1);
        var targetedMember = validTargets[targetIndex];
        trace("Enemy targets: " + targetedMember.name);

        var attackList:Array<Dynamic> = (activeEnemyBattle.data != null && activeEnemyBattle.data.attacks != null) ? activeEnemyBattle.data.attacks : [];
        var chosenAttack:Dynamic = null;
        if (attackList.length > 0)
        {
            var atkIdx = FlxG.random.int(0, attackList.length - 1);
            chosenAttack = attackList[atkIdx];
        }

        currentEnemyAttack = new EnemyAttack(targetedMember, chosenAttack, tensionBar, playerBattle, updatePartyUI, function() 
        {
            var deathSoulX:Null<Float> = currentEnemyAttack != null && currentEnemyAttack.soul != null ? currentEnemyAttack.soul.x : null;
            var deathSoulY:Null<Float> = currentEnemyAttack != null && currentEnemyAttack.soul != null ? currentEnemyAttack.soul.y : null;

            if (currentEnemyAttack != null)
            {
                remove(currentEnemyAttack, true);
                currentEnemyAttack = null;
            }

            if (isAllPartyDowned())
            {
                openSubState(new GameOverSubState(deathSoulX, deathSoulY));
            }
            else
            {
                startNewPlayerTurn();
            }
        });
        add(currentEnemyAttack);

        remove(tensionBar, true);
        add(tensionBar);

        for (ui in interactUIs)
        {
            remove(ui, true);
            add(ui);
        }

        remove(playerBattle, true);
        add(playerBattle);
        
        remove(activeEnemyBattle, true);
        add(activeEnemyBattle);

        // Add Target Icon
        var targetIcon = new FlxSprite(playerBattle.x + 40, playerBattle.y + 40);
        targetIcon.loadGraphic(AssetPaths.target_icon__png, true, 34, 34);
        targetIcon.animation.add("active", [0, 1], 2, true);
        targetIcon.animation.play("active");
        targetIcon.scale.set(2.5, 2.5);
        add(targetIcon);

        // Enemy speech bubble
        var bubbleX = activeEnemyBattle.x - 120;
        var bubbleY = activeEnemyBattle.y - 40;
        var speechText = "";
        var animId = 1;
        var dialogues:Array<Dynamic> = (activeEnemyBattle.data != null && activeEnemyBattle.data.dialogues != null) ? activeEnemyBattle.data.dialogues : [];
        if (dialogues.length > 0)
        {
            var d = dialogues[FlxG.random.int(0, dialogues.length - 1)];
            if (d.text != null) speechText = d.text;
            if (d.animId != null) animId = d.animId;
        }
        var speech = new EnemySpeech(bubbleX, bubbleY, animId, speechText, 16, 0xFF000000);
        add(speech);

        new FlxTimer().start(2.5, function(_) 
        {
            targetIcon.destroy();

            if (currentEnemyAttack != null) { currentEnemyAttack.startArena(); }
            if (speech != null) { speech.destroy(); speech = null; }
        });
    }

    function startNewPlayerTurn():Void
    {
        for (member in partyData)
        {
            member.resetTurn();
        }

        updatePartyUI();

        changeTurn(1);
        setState(MENU_SELECT);

        var turnTexts:Array<String> = (activeEnemyBattle.data != null && activeEnemyBattle.data.turnTexts != null) ? activeEnemyBattle.data.turnTexts : [];
        var turnText:String = "Pre-attack text!";
        if (turnTexts.length > 0)
        {
            var textIdx = (activeEnemyBattle.totalTurns) % turnTexts.length;
            turnText = turnTexts[textIdx];
        }
        else
        {
            turnText = activeEnemyBattle.data.introText;
        }
        activeEnemyBattle.totalTurns++;

        if (battleInfo != null)
        {
            battleInfo.visible = true;
            battleInfo.displayNewText("* " + turnText);
        }
    }

    public function updatePartyUI():Void
    {
        if (interactUIs == null || partyData == null) return;

        for (i in 0...interactUIs.length)
        {
            if (i < partyData.length && interactUIs[i] != null)
            {
                interactUIs[i].updateHP(partyData[i].currentHp, partyData[i].maxHp);
            }
        }
    }

    public function isAllPartyDowned():Bool
    {
        for (member in partyData)
        {
            if (!member.isDowned()) return false;
        }
        return true;
    }

    function changeTurn(playerIndex:Int):Void
    {
        if (partyData.length == 0) return;

        var startIndex = (playerIndex - 1) % partyData.length;
        if (startIndex < 0) startIndex += partyData.length;

        var selectedIndex = -1;
        for (offset in 0...partyData.length)
        {
            var candidateIndex = (startIndex + offset) % partyData.length;
            if (!partyData[candidateIndex].isDowned())
            {
                selectedIndex = candidateIndex;
                break;
            }
        }

        if (selectedIndex < 0) return;
        turnLogic.setTurn(selectedIndex + 1);
        
        for (i in 0...interactUIs.length)
        {
            interactUIs[i].setActive((i + 1) == (selectedIndex + 1));
        }
    }

    function hasPendingPartyActions():Bool
    {
        for (member in partyData)
        {
            if (!member.isDowned() && !member.actionUsed) return true;
        }
        return false;
    }

    function findNextPendingPartyTurn(startIndex:Int):Int
    {
        if (partyData.length == 0) return -1;

        var normalizedStart = startIndex % partyData.length;
        if (normalizedStart < 0) normalizedStart += partyData.length;

        for (offset in 0...partyData.length)
        {
            var memberIndex = (normalizedStart + offset) % partyData.length;
            var member = partyData[memberIndex];
            if (!member.isDowned() && !member.actionUsed) return memberIndex + 1;
        }
        return -1;
    }

    public function endBattle(isDefeatedOrSpared:Bool = true):Void
    {
        if (isEndingBattle) return;
        isEndingBattle = true;

        if (battleMusic != null) battleMusic.destroy();
        if (FlxG.sound.music != null) FlxG.sound.music.fadeOut(1.0, function(_) { FlxG.sound.music.stop(); });

        if (activeEnemyBattle != null) FlxTween.tween(activeEnemyBattle, {alpha: 0}, 1.0);
        if (battleBox != null) battleBox.end();
        if (tensionBar != null) tensionBar.end();
        if (battleInfo != null) FlxTween.tween(battleInfo, {alpha: 0}, fadeDuration);
        if (currentAttackSequence != null)
        {
            remove(currentAttackSequence, true);
            currentAttackSequence.destroy();
            currentAttackSequence = null;
        }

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