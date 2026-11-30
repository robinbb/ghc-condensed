module WarnNoncanonical where

import Prelude (fromInteger)

import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return, (>>), (>>=)))
import Control.Applicative (Applicative(liftA2, pure, (*>)))
import Data.Int (Int)
import Data.Semigroup (Semigroup((<>)))
import Data.Monoid (Monoid(mappend, mempty))
import Prelude (Num((+)), undefined)

import qualified Data.Semigroup as Semi

-- -fwarn-noncanonical-monoid-instances
newtype S = S Int

instance Semi.Semigroup S where
  (<>) = mappend

instance Monoid S where
  S a `mappend` S b = S (a+b)
  mempty = S 0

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
