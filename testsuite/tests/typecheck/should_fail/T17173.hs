{-# LANGUAGE TypeApplications #-}

module T17173 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- This now fails with eager instantiation
foo = (let myId :: forall a. a -> a; myId x = x in myId) @Bool True
