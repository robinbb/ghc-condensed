{-# LANGUAGE MonoLocalBinds #-}
module T7268 where

import Data.Bool (Bool)
import Prelude (error)

data X = X { a :: forall a . a -> Bool }

ida :: forall b. b -> Bool
X { a = ida } = error "urk"

bar :: c -> Bool
bar = ida

