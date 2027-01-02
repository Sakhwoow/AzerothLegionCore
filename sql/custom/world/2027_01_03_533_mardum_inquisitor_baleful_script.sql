-- #533 Мардум, задание 39049 «Всевидящее око»: у Инквизитора Зловеща (93105) не была привязана программа боя
-- npc_inquisitor_baleful (в DBErrors: "Script named 'npc_inquisitor_baleful' does not have a script name assigned in database").
-- Без неё при смерти не засчитываются цели 105946 и 96159 и не изучается Пронзающий взгляд (195447).
-- Вступает в силу при запуске мира (плановый перезапуск Legion 07.00 или 19.00).
-- Откат: UPDATE creature_template SET ScriptName='' WHERE entry=93105 AND ScriptName='npc_inquisitor_baleful';
UPDATE creature_template SET ScriptName='npc_inquisitor_baleful' WHERE entry=93105 AND ScriptName='';
