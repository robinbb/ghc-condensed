{-# LANGUAGE RequiredTypeArguments, LinearTypes #-}
module T24159_pat_parse_error_2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f (a %d -> b) = ()
