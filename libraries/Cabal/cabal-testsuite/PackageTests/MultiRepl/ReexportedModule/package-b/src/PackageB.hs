module PackageB (someFunc) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- reexport from package-a
import PreludeA
-- Normal import from package-a
import PackageA ()

someFunc :: IO ()
someFunc = putStrLn "someFunc"
