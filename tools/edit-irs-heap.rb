#!/usr/bin/env ruby
# frozen_string_literal: true
# The ghc-heap test rewrites for the incomplete-record-selectors removal.
R = File.expand_path('..', __dir__)
def edit(path, pairs)
  full = File.join(R, path)
  text = File.read(full)
  pairs.each do |old, new|
    n = text.scan(old).size
    abort "#{path}: #{n} matches for #{old.inspect[0, 70]}" unless n == 1
    text = text.sub(old, new)
  end
  File.write(full, text)
  puts "edited #{path} (#{pairs.size})"
end

# heap_all: compareClosures matched only the expected closure and passed
# the partial selectors as functions; now both closures are matched.
path = File.join(R, 'libraries/ghc-heap/tests/heap_all.hs')
lines = File.read(path).lines
from = lines.index { |l| l.start_with?('compareClosures :: Closure -> Closure -> Bool') }
to = lines.index { |l| l.start_with?('    sEq select c1 c2 = select c1 == select c2') }
abort 'heap_all: range not found' unless from && to && to > from
two = [%w[Constr dataArgs name], %w[Fun dataArgs], %w[Thunk dataArgs]]
new_block = <<-'HS'
compareClosures :: Closure -> Closure -> Bool
compareClosures expected actual =
    -- Determine which fields to compare based upon the expected closure
    -- type; a selector of a field that not every constructor has is an
    -- error in this compiler, so the actual closure is matched as well
    case expected of
      ConstrClosure{ info = i1, dataArgs = d1, name = n1 } -> case actual of
        ConstrClosure{ info = i2, dataArgs = d2, name = n2 }
          -> all id [ itblEq i1 i2, d1 == d2, n1 == n2 ]
        _ -> False
      FunClosure{ info = i1, dataArgs = d1 } -> case actual of
        FunClosure{ info = i2, dataArgs = d2 } -> all id [ itblEq i1 i2, d1 == d2 ]
        _ -> False
      ThunkClosure{ info = i1, dataArgs = d1 } -> case actual of
        ThunkClosure{ info = i2, dataArgs = d2 } -> all id [ itblEq i1 i2, d1 == d2 ]
        _ -> False
      SelectorClosure{ info = i1 } -> case actual of
        SelectorClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      PAPClosure{ info = i1, arity = a1, n_args = n1 } -> case actual of
        PAPClosure{ info = i2, arity = a2, n_args = n2 }
          -> all id [ tipeEq i1 i2, a1 == a2, n1 == n2 ]
        _ -> False
      APClosure{ info = i1, arity = a1, n_args = n1 } -> case actual of
        APClosure{ info = i2, arity = a2, n_args = n2 }
          -> all id [ tipeEq i1 i2, a1 == a2, n1 == n2 ]
        _ -> False
      APStackClosure{ info = i1 } -> case actual of
        APStackClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      IndClosure{ info = i1 } -> case actual of
        IndClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      BCOClosure{ info = i1, arity = a1, bitmap = b1 } -> case actual of
        BCOClosure{ info = i2, arity = a2, bitmap = b2 }
          -> all id [ tipeEq i1 i2, a1 == a2, b1 == b2 ]
        _ -> False
      BlackholeClosure{ info = i1 } -> case actual of
        BlackholeClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      ArrWordsClosure{ info = i1, bytes = b1, arrWords = w1 } -> case actual of
        ArrWordsClosure{ info = i2, bytes = b2, arrWords = w2 }
          -> all id [ tipeEq i1 i2, b1 == b2, w1 == w2 ]
        _ -> False
      MutArrClosure{ info = i1, mccPtrs = p1, mccSize = s1 } -> case actual of
        MutArrClosure{ info = i2, mccPtrs = p2, mccSize = s2 }
          -> all id [ tipeEq i1 i2, p1 == p2, s1 == s2 ]
        _ -> False
      MVarClosure{ info = i1 } -> case actual of
        MVarClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      MutVarClosure{ info = i1 } -> case actual of
        MutVarClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      BlockingQueueClosure{ info = i1 } -> case actual of
        BlockingQueueClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      WeakClosure{ info = i1 } -> case actual of
        WeakClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      IntClosure{ ptipe = p1, intVal = v1 } -> case actual of
        IntClosure{ ptipe = p2, intVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      WordClosure{ ptipe = p1, wordVal = v1 } -> case actual of
        WordClosure{ ptipe = p2, wordVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      Int64Closure{ ptipe = p1, int64Val = v1 } -> case actual of
        Int64Closure{ ptipe = p2, int64Val = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      Word64Closure{ ptipe = p1, word64Val = v1 } -> case actual of
        Word64Closure{ ptipe = p2, word64Val = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      AddrClosure{ ptipe = p1, addrVal = v1 } -> case actual of
        AddrClosure{ ptipe = p2, addrVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      FloatClosure{ ptipe = p1, floatVal = v1 } -> case actual of
        FloatClosure{ ptipe = p2, floatVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      DoubleClosure{ ptipe = p1, doubleVal = v1 } -> case actual of
        DoubleClosure{ ptipe = p2, doubleVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      _ -> error $ "Don't know how to compare expected closure: "
                   ++ show expected
  where
    -- The closure types agree
    tipeEq :: StgInfoTable -> StgInfoTable -> Bool
    tipeEq i1 i2 = tipe i1 == tipe i2

    -- The closure types and layouts agree
    itblEq :: StgInfoTable -> StgInfoTable -> Bool
    itblEq i1 i2 = all id [ tipeEq i1 i2, ptrs i1 == ptrs i2, nptrs i1 == nptrs i2 ]
HS
lines[from..to] = [new_block]
File.write(path, lines.join)
puts "rewrote compareClosures (lines #{from + 1}-#{to + 1})"
edit('libraries/ghc-heap/tests/heap_all.hs', [
  ["import Data.Function (id, ($), (.))\n", "import Data.Function (id, ($))\n"]
])

edit('libraries/ghc-heap/tests/stack_big_ret.hs', [
  ["import Data.Function (($), (.))\n", "import Data.Function (($))\n"],
  ["  let cs = (stack_payload . head) $ filter isBigReturnFrame stackFrames\n",
   "  let cs = case head (filter isBigReturnFrame stackFrames) of\n" \
   "             RetSmall { stack_payload = p } -> p\n" \
   "             RetBig { stack_payload = p } -> p\n" \
   "             _ -> error \"No match in record selector stack_payload\"\n"],
  ["      c <- getBoxedClosureData b\n" \
   "      assertEqual CONSTR_0_1 $ (tipe . info) c\n" \
   "      assertEqual \"I#\" (name c)\n" \
   "      assertEqual \"ghc-internal\" (pkg c)\n" \
   "      assertEqual \"GHC.Internal.Types\" (modl c)\n" \
   "      assertEqual True $ (null . ptrArgs) c\n" \
   "      assertEqual [w] (dataArgs c)\n" \
   "      pure ()\n",
   "      c <- getBoxedClosureData b\n" \
   "      case c of\n" \
   "        ConstrClosure { info = i, ptrArgs = pa, dataArgs = da, pkg = p, modl = m, name = n } -> do\n" \
   "          assertEqual CONSTR_0_1 (tipe i)\n" \
   "          assertEqual \"I#\" n\n" \
   "          assertEqual \"ghc-internal\" p\n" \
   "          assertEqual \"GHC.Internal.Types\" m\n" \
   "          assertEqual True (null pa)\n" \
   "          assertEqual [w] da\n" \
   "        _ -> error \"checkArg: expected a constructor closure\"\n" \
   "      pure ()\n"]
])

edit('libraries/ghc-heap/tests/stack_underflow.hs', [
  ["import Data.Function ((.))\n", ''],
  ["import Prelude (Num((-)))\n", "import Prelude (Num((-)))\nimport Prelude (error)\n"],
  ["  let stackFrames = map (ssc_stack . nextChunk) underflowFrames\n",
   "  let stackFrames = map nextChunkFrames underflowFrames\n"],
  ["    ( not (any null stackFrames)\n    )\n",
   "    ( not (any null stackFrames)\n    )\n" \
   "  where\n" \
   "    nextChunkFrames (UnderflowFrame { nextChunk = c }) = ssc_stack c\n" \
   "    nextChunkFrames _ = error \"No match in record selector nextChunk\"\n"]
])
