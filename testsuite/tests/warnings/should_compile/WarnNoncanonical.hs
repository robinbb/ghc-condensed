module WarnNoncanonical where

import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return, (>>), (>>=)))
import Control.Applicative (Applicative(liftA2, pure, (*>)))
import Prelude (undefined)

-- -Wnoncanonical-monad-instances
newtype M a = M a

instance Functor M where
  fmap = undefined

instance Applicative M where
  liftA2 = undefined
  pure = return
  (*>) = (>>)

instance Monad M where
  return = undefined
  (>>=) = undefined
  (>>) = undefined
