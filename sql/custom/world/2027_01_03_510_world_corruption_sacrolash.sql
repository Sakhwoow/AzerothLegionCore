-- #510: Порча (146739) безусловно вешала замедление легендарных наручей (207953) на любом уровне.
-- Замедление теперь накладывает spell_warl_corruption_effect::HandleApply только при ауре 207952.
-- Строку -146739 / -207953 (снятие вместе с Порчей) не трогать.
-- Откат:
-- INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES (146739, 207953, 1, 'Темный удар Сакролаш');
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 146739 AND `spell_effect` = 207953 AND `type` = 1;
