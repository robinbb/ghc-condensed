
module ParserLambdaCase where

import Prelude (fromInteger)
import Prelude (error)

f1 = \case "1" -> 1
           _ -> error "f1: unexpected value"
f2 = \ {- comment1 {- comment2 -} -} case "1" -> 1; "2" -> 2; _ -> error "f2: unexpected value"
f3 = \ -- comment
       case "1" -> 1
            "2" -> 2
            _ -> error "f3: unexpected value"
f4 = \casex -> casex
f5 = \ case { "1" -> 1; "2" -> 2; _ -> error "f5: unexpected value" }

