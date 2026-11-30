{-# LANGUAGE Trustworthy #-}
-- | Zipping and aligning of functors with non-uniform shapes.
--
--
module Data.Semialign (
    -- * Classes
    Semialign (..),
    Align (..),
    Unalign (..),
    Zip (..),
    Repeat (..),
    Unzip (..),
    unzipDefault,
    -- * Specialized aligns
    salign, padZip, padZipWith,
    lpadZip, lpadZipWith,
    rpadZip, rpadZipWith,
    alignVectorWith,
    ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Semialign.Internal
