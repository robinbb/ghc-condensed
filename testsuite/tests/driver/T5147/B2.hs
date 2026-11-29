{-# LANGUAGE TypeFamilies #-}
module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Entity v where
   data Fields v

-- Remove instance
-- instance Show (Fields v) where show = undefined

