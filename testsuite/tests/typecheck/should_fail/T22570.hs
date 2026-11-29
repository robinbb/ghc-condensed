{-# LANGUAGE QuantifiedConstraints #-}
module T22570 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class SomeClass a
class OtherClass

type SomeClassUnit = OtherClass => SomeClass () :: Constraint

instance SomeClassUnit

type SomeClassSyn a = OtherClass => SomeClass a :: Constraint

instance SomeClassSyn ()
