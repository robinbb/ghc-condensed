{-# LANGUAGE ImplicitParams #-}
{-# LANGUAGE TemplateHaskell #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH

$(fmap (:[]) (implicitParamBindD "x" [e| 1 |]))
