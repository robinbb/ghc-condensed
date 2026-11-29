{-# LANGUAGE TemplateHaskell, TypeFamilies #-}

module T15433a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T15433_aux ( wild )

type T = $wild
