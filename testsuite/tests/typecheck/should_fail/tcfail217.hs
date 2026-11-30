-- Test we can't hide cycles with type synonyms
{-# LANGUAGE ConstraintKinds, UndecidableInstances #-}
module TcFail where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List (null)
import Data.Bool (Bool(False, True), (&&))
import Data.Int (Int)

type Aish = A

class Aish a => A a where
