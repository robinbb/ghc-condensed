{-# OPTIONS_GHC -fdefer-out-of-scope-variables #-}

module T20472 where

import Prelude (Bool(True))  -- Prelude on purpose: the note below is about it

a = nonexistent
b = Prelude.nonexistent
c = True
d = Nonexistent.x
