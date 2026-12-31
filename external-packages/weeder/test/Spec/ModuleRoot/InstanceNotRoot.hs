module Spec.ModuleRoot.InstanceNotRoot (C(..), T(..)) where

import Prelude

class C a where
  method :: a -> a

data T = T

instance C T where
  method = id
