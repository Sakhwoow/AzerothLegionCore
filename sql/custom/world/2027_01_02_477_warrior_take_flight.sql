-- #477 Legion: «Возвращение на Расколотый берег» (38904 Орда, 42815 Альянс), щелчок по ездовому не работает.
-- 1) У Макки 100519 и Элитного грифона 108973 нет флага щелчка (UNIT_NPC_FLAG_SPELLCLICK = 16777216),
--    клиент не даёт по ним кликнуть. Строки creature.npcflag у обоих 0, то есть берётся флаг шаблона.
-- 2) Привязка скрипта к заклинаниям щелчка 193478 (Макка) и 216520 (грифон). Нужна сборка с
--    spell_class_hall_warrior_take_flight, до неё не применять (без скрипта щелчок призовёт пустого ездового).
-- Откат:
--   UPDATE `creature_template` SET `npcflag` = `npcflag` & ~16777216 WHERE `entry` IN (100519, 108973);
--   DELETE FROM `spell_script_names` WHERE `spell_id` IN (193478, 216520) AND `ScriptName` = 'spell_class_hall_warrior_take_flight';
UPDATE `creature_template` SET `npcflag` = `npcflag` | 16777216 WHERE `entry` IN (100519, 108973) AND (`npcflag` & 16777216) = 0;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (193478, 216520) AND `ScriptName` = 'spell_class_hall_warrior_take_flight';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(193478, 'spell_class_hall_warrior_take_flight'),
(216520, 'spell_class_hall_warrior_take_flight');
