{-# LANGUAGE TemplateHaskell #-}

module T11452 where

import Prelude  -- prelude-imports: no dump; list the names by hand

impred :: (forall a. a -> a) -> ()
impred = $$( [|| \_ -> () ||] )
