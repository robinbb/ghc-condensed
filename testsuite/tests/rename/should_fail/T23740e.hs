{-# LANGUAGE RequiredTypeArguments #-}

module T23740e where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T (a :: id) = MkT