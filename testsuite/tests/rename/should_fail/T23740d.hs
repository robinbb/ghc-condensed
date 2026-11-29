{-# LANGUAGE RequiredTypeArguments #-}

module T22513d where

import Prelude  -- prelude-imports: no dump; list the names by hand

f (Just (x :: id) :: Maybe id) = x