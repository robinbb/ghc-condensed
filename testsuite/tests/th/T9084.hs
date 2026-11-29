{-# LANGUAGE TemplateHaskell #-}

module T9084 where

import Prelude  -- prelude-imports: no dump; list the names by hand

$([d|
   class C a where
     meth :: a -> a
     meth = undefined -- give a (silly) default
     {-# MINIMAL meth #-}
   |])
