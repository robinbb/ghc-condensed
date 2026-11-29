{-# LANGUAGE RecordWildCards #-}
module T21101 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data D = D Int Bool

f :: D -> ()
f D{..} = ()
