{-# LANGUAGE GHC2021 #-}

module T23776 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

foo :: Maybe a -> Maybe a
foo (Just @b x) = Just @b x
foo _ = Nothing
