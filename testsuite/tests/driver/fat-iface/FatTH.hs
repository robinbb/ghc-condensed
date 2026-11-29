{-# LANGUAGE TemplateHaskell #-}
module FatTH where

import Prelude  -- prelude-imports: no dump; list the names by hand

import FatQuote

top = $(a)
