{-# LANGUAGE RequiredTypeArguments #-}
module T24159_pat_parse_error_1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f (a -> b) = ()
