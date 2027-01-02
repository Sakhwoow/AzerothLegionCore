-- #490: у Даники 93823 не привязан скрипт npc_danica_the_reclaimer (есть в class_hall_warrior.cpp), AIName пуст.
-- Без него принятие 39654 ничего не запускает: личная Даника не появляется, цель «Следуйте за Даникой» (103036) не засчитывается.
-- Проверка «до»: select ScriptName from creature_template where entry=93823;  (пусто)
-- Откат: UPDATE creature_template SET ScriptName='' WHERE entry=93823;
UPDATE `creature_template` SET `ScriptName`='npc_danica_the_reclaimer' WHERE `entry`=93823 AND `ScriptName`='';
