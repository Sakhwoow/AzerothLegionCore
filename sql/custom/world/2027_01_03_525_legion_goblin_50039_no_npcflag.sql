-- #525 Legion: гоблин-убийца (50039) не атакуется правой кнопкой.
-- У враждебного по смыслу моба стоит флаг «выдаёт задания» (npcflag 2) и 8 строк выдачи.
-- Задания 28791-28797 и 29081 выдаёт и принимает NPC 823, эти строки не трогаются.
UPDATE legion_world.creature_template SET npcflag = 0 WHERE entry = 50039 AND npcflag = 2;
DELETE FROM legion_world.creature_queststarter
 WHERE id = 50039 AND quest IN (28791,28792,28793,28794,28795,28796,28797,29081);

-- проверка: ожидается 0, 0, 8
SELECT (SELECT npcflag FROM legion_world.creature_template WHERE entry = 50039) AS npcflag,
       (SELECT COUNT(*) FROM legion_world.creature_queststarter WHERE id = 50039) AS goblin_rows,
       (SELECT COUNT(*) FROM legion_world.creature_queststarter WHERE id = 823
          AND quest IN (28791,28792,28793,28794,28795,28796,28797,29081)) AS willem_rows;
