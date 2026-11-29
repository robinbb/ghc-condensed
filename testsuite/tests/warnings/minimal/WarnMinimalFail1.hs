module WarnMinimalFail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

global :: Int
global = 0
{-# MINIMAL global #-} -- invalid, should only be used inside a class declaration
