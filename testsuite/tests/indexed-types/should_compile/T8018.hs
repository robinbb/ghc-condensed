
module T8018 where

import Prelude

data Foo a = Bar (F a)

type family F a where
  F (Foo _) = Bool