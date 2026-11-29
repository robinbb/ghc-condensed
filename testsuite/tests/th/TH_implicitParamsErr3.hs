{-# LANGUAGE ImplicitParams #-}
{-# LANGUAGE TemplateHaskell #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH

main = print $(letE [implicitParamBindD "invalid name" [e| "hi" |]]
                    (implicitParamVarE "invalid name"))
