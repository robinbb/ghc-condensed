{-# LANGUAGE TemplateHaskell #-}

-- Test error message when the code in a splice
-- fails in an immediate fashion (e.g. with a
-- pattern match failure)

module ShouldCompile where

import Prelude  -- prelude-imports: no dump; list the names by hand

$( case reverse "no" of
        [] -> return []
        _ -> error "the splice fails"
 )
