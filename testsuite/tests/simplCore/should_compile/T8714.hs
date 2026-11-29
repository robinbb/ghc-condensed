{-# LANGUAGE ExistentialQuantification #-}
module T8714 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data HLState = forall a. HLState (a -> a) !a

data BufferImpl = FBufferData !HLState

focusAst :: BufferImpl -> HLState
focusAst (FBufferData (HLState f x)) = HLState f (f x)
