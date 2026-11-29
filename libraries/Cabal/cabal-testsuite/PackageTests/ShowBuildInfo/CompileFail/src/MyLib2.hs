module MyLib2 (someFunc2) where

import Prelude  -- prelude-imports: no dump; list the names by hand

someFunc2 :: IO ()
-- Intentional typo, should fail to compile
someFunc2 = putStrn "someFunc"
--          ^^------- missing 'L'
