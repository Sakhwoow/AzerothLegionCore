-- #100958 Бригадир Шумовик (3051, Supervisor Fizsprocket), Мулгор, задания 26180 / 765.
-- В SmartAI при агро стоял 7973 «Призыв загадочной гадюки» (5755, 19 ур. элита, без срока) вместо
-- 79733 «Командирский крик» (как у 5824 Captain Flat Tusk): гадюка оставалась и множилась.
-- Применено на прод legion_world 01.01.2027 руками. Откат:
-- UPDATE smart_scripts SET action_param1=7973 WHERE entryorguid=3051 AND source_type=0 AND id=0 AND action_type=11 AND action_param1=79733;
UPDATE `smart_scripts` SET `action_param1`=79733 WHERE `entryorguid`=3051 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=7973;
