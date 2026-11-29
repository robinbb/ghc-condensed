{-# LANGUAGE Haskell2010 #-}
module T1830_1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH.Syntax (Lift)

data Foo a = Foo a deriving Lift
