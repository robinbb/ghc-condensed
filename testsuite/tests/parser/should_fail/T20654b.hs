
{-# LANGUAGE ImplicitParams, ImpredicativeTypes #-}

module T20654b where

import Prelude  -- prelude-imports: no dump; list the names by hand

bar :: (?ip1 :: ?ip2 :: Int) => Int
bar = ?ip2
