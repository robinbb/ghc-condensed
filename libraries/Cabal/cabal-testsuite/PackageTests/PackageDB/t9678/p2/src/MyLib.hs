{-# LANGUAGE PackageImports #-}
module MyLib (someFunc) where

import Prelude  -- prelude-imports: no dump; list the names by hand
import "p1" MyLib ()
import "p3" MyLib ()

someFunc :: IO ()
someFunc = putStrLn "someFunc"
