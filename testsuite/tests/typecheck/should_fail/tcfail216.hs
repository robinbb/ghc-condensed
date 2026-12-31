{-# LANGUAGE ConstraintKinds, UndecidableInstances #-}
module TcFail where

import Prelude

class cls (A cls) => A cls c where
