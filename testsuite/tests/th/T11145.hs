{-# LANGUAGE GADTs #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE TemplateHaskell #-}
module T11145 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data family Fuggle x y

[d| data instance Fuggle Int (Maybe (_,_)) where
      MkFuggle :: Fuggle Int (Maybe Bool) |]
