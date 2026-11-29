{-# LANGUAGE CPP #-}
module MyLib (someFunc) where

import Prelude  -- prelude-imports: no dump; list the names by hand

someFunc :: IO String
someFunc = pure LIB
