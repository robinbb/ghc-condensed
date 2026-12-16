{-# LANGUAGE PackageImports #-}
module MyLib (someFunc) where

import Prelude  -- prelude-imports: no dump; list the names by hand
import "one-custom" MyLib ()

someFunc :: IO ()
someFunc = putStrLn "someFunc"
