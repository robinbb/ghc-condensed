{-# LANGUAGE GHC2021 #-}
module T19843l where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo = LongName
data FongName
wrongName = wrongName

type Bar = WrongName
