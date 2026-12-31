module Tagged where

import Prelude

newtype Tagged s b = Tagged b deriving Eq
