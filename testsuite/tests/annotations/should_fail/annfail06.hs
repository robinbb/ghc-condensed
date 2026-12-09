{-# LANGUAGE StandaloneDeriving #-}

module Annfail06 where
-- Testing that we don't accept Typeable or Data instances defined in the same module

import Prelude  -- prelude-imports: no dump; list the names by hand

import Annfail06_Help

import Data.Data
import Data.Typeable

deriving instance Typeable InstancesInWrongModule

instance Data InstancesInWrongModule where
    gfoldl  k z = undefined
    gunfold k z = undefined
    toConstr = error "toConstr: not implemented"
    dataTypeOf = error "dataTypeOf: not implemented"

{-# ANN module InstancesInWrongModule #-}

{-# ANN type Foo InstancesInWrongModule #-}
data Foo = Bar

{-# ANN f InstancesInWrongModule #-}
f x = x
