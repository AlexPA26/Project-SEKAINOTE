package main.battle;

enum BattleState
{
    MENU_SELECT;   // Choosing FIGHT, ACT, ITEM, etc.
    FIGHT_SELECT;
    FIGHT_TARGET;  // Selecting an enemy to attack
    ACT_SELECT;
    ACT_TARGET; // Selecting an enemy to act on
    ACTING; // Currently acting, you can only skip text
    MAGIC_SELECT;
    MAGIC_TARGET; // Selecting an enemy to cast on
    MAGIC_USING; // Currently using magic
    ITEM_SELECT;   // Choosing an item from inventory
    DEFEND_SELECT; // Player defended
    SPARE_SELECT;  // Selecting an enemy to spare
    ENEMY_TALK; // Enemy text before attacking, displays the TARGET
    ENEMY_ATTACK; // Enemy attacking phase
    PLAYER_DOWN; // Turn skipped for this member of the party
    ATTACK_SEQUENCE; // Player timing hit-bar minigame
    ATTACK_RESOLVING; // Characters swinging, enemies taking damage
    ENEMY_PHASE; // Enemy turn / dummy enemy event
    VICTORY;
}