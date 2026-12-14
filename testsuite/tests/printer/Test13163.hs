{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE PatternSynonyms #-}
module T13163
  ( Record(..)
  , type (?)(..)
  , f, type (+), data Single
  ) where

import Data.Promotion.Prelude (type (:+$), type (:*$), type (:^$), type (:-$))
import Options.Generic (Generic, ParseRecord, type (<?>)(..))
import GHC.TypeLits

pattern Single x = [x]

f = undefined
