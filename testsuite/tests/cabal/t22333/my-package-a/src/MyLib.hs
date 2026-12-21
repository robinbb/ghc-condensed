module MyLib (someFunc) where

import Prelude  -- prelude-imports: no dump; list the names by hand
-- my-package-b is depended on for the re-export of LibB
import LibB ()

someFunc :: IO ()
someFunc = putStrLn "someFunc"
