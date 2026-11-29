{-# LANGUAGE CApiFFI #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import Foreign

foreign import capi "wrapper"
  wrapBool :: Bool -> IO (FunPtr Bool)

main = pure ()
