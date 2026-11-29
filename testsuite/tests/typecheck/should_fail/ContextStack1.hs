{-# LANGUAGE UndecidableInstances #-}

module ContextStack1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Cls a where meth :: a

instance Cls [a] => Cls a

t :: ()
t = meth
