{-# LANGUAGE CPP #-}

module CPP where

import Prelude  -- prelude-imports: no dump; list the names by hand

#define HIDING  hiding
#define NEEDLES needles

-- | For HIDING NEEDLES.
data Haystack = Haystack
