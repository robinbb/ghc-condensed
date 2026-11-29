{-# LANGUAGE DerivingVia #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}
module Bug where

import Data.Function (id)
import Data.Eq (Eq)
import Prelude (seq, undefined)

newtype List a = MkList [a]
deriving via forall a. [a] instance Eq a => Eq (List a)

class C a where
  m :: forall b. a -> b -> b
  m _ = undefined @_ @a `seq` id @b

instance C [a] where
  m :: forall b. [a] -> b -> b
  m _ = undefined @_ @a `seq` id @b
