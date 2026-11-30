{-# LANGUAGE AllowAmbiguousTypes, TypeFamilies #-}

-- The type of 'run' is actually ambiguous

module T5934 where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Int (Int)
import Data.Kind (Type)
import Control.Monad.ST

data Gen s
type GenST s = Gen (PrimState (ST s))

run :: (forall s. GenST s) -> Int
run = 0 

type family PrimState (m :: Type -> Type)
