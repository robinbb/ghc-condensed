{-# LANGUAGE PartialTypeSignatures #-}

module T23154 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

f x = x :: (_ :: (TYPE (_ _)))
