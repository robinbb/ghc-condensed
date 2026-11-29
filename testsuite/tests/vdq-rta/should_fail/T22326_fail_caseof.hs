{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_caseof where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int -> Bool
f x =
  case x of
    (type _) -> True
    _        -> False