-- #380 Legion: после сценки на корабле «Битва за Расколотый берег» не ставила в очередь сценарий.
-- Привязка сцены 1335 к скрипту scene_q42740_broken_shore (нужна сборка с этим скриптом).
-- Откат: UPDATE `scene_template` SET `ScriptName` = '' WHERE `SceneId` = 1335;
UPDATE `scene_template` SET `ScriptName` = 'scene_q42740_broken_shore' WHERE `SceneId` = 1335 AND `ScriptName` = '';
