{-# LANGUAGE TypeApplications #-}

module T16635b where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Unit = U
data P a = MkP

-- OK.
f =      (Just @a :: forall a. a -> Maybe a) U

-- Fails because we cannot generalize to (/\a. Just @a)
--            but NOT because @a is not in scope.
type F = (Just @a :: forall a. a -> Maybe a) U
