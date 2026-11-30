{-# LANGUAGE ConstraintKinds, UndecidableInstances #-}
module TcFail where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List (null)
import Data.Bool (Bool(False, True), (&&))
import Data.Int (Int)

class cls (A cls) => A cls c where
