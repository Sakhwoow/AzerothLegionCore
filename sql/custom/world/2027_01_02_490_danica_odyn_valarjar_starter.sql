-- #490 Legion: после «Возвращения на Расколотый берег» (38904 Орда, 42815 Альянс) никто не выдаёт
-- «Один и валарьяры» (39654). В creature_queststarter у Даники 93823 нет строки на 39654 (0 строк на это задание
-- во всей таблице), а её SmartAI на принятие задания (событие 19) запускает проход к Одину. Заканчивает 39654 Один
-- (96469 и 96589), начинать должна Даника (в описании задания говорит она). Сдают 38904 и 42815 тоже ей.
-- Перед применением: select * from creature_queststarter where id=93823; (должно быть пусто).
-- Откат:
--   DELETE FROM `creature_queststarter` WHERE `id` = 93823 AND `quest` = 39654;
DELETE FROM `creature_queststarter` WHERE `id` = 93823 AND `quest` = 39654;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (93823, 39654);
