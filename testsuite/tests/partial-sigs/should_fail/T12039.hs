{-# LANGUAGE PartialTypeSignatures #-}

module T12039 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Num _ => B a
