{-# LANGUAGE TemplateHaskell #-}
module Go where
import Prelude  -- prelude-imports: no dump; list the names by hand
import THFuns
-- impl fills sig-with-th's signature, renamed Impl
import Impl ()

thfun ''Int
