{-# LANGUAGE RequiredTypeArguments #-}
module T24159_pat_parse_error_6 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f (forall a -> b) = ()
