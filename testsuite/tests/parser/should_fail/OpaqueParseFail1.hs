module OpaqueParseFail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f = id
{-# OPAQUE[1] f #-}
