module NoncanonicalMonad where

import Data.Functor (Functor(fmap))
import Control.Monad (Monad(return, (>>), (>>=)))
import Control.Applicative (Applicative(liftA2, pure, (*>)))
import Prelude (undefined)

-- pure and (*>) through return and (>>), and a return and (>>) other
-- than pure and (*>): all errors.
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

-- Eta-expanded, prefix and infix: errors, since the only return and (>>)
-- a Monad instance may define are pure and (*>) themselves.
newtype E a = E a

instance Functor E where
  fmap = undefined

instance Applicative E where
  liftA2 = undefined
  pure x = return x
  a *> b = a >> b

instance Monad E where
  (>>=) = undefined

newtype P a = P a

instance Functor P where
  fmap = undefined

instance Applicative P where
  liftA2 = undefined
  pure = undefined
  (*>) a b = (>>) a b

instance Monad P where
  (>>=) = undefined

-- Canonical: accepted.
newtype C a = C a

instance Functor C where
  fmap = undefined

instance Applicative C where
  liftA2 = undefined
  pure = C
  _ *> b = b

instance Monad C where
  return = pure
  (>>=) = undefined
  (>>) = (*>)
