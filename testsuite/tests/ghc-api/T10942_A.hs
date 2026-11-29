{-

A normal comment, to check if we can still pick up the CPP directive after it.

-}
-- Check that we can parse a file with leading comments

-- ^ haddock
-- * haddock
-- | haddock
-- $ haddock
{-# LANGUAGE CPP #-}
module T10942 where

import Prelude  -- prelude-imports: no dump; list the names by hand

main = return ()
