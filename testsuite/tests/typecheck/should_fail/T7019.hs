{-# LANGUAGE TypeFamilies         #-}
{-# LANGUAGE ConstraintKinds      #-}
{-# LANGUAGE UndecidableInstances #-}

module T7019a where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype Free c a = Free { runFree :: forall r. c r => (a -> r) -> r }

type C c = forall a. c (Free c a)

-- Notice that C is a synonym, illegal!
instance C c => Monad (Free c) where
  return a = Free ($ a)
  Free f >>= g = f g


