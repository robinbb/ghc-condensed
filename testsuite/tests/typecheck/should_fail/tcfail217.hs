-- Test we can't hide cycles with type synonyms
{-# LANGUAGE ConstraintKinds, UndecidableInstances #-}
module TcFail where

import Prelude

type Aish = A

class Aish a => A a where
