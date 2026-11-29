{-# LANGUAGE TemplateHaskell #-}

module T11941 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Monoid

const (return []) $ mempty { getFrst = Just () }
