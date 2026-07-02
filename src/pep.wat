(module
  (memory (import "" "") 0)

  (global $r (mut i32) (i32.const 0))

  (global $R (mut i32) (i32.const 0))
  (global $L (mut i32) (i32.const 0))
  (global $C (mut i32) (i32.const 0))
  (global $F (mut i32) (i32.const 128))

  (global $N (mut i32) (i32.const 0))

  (func $b (result i32)
    (local $p i32)
    global.get $r
    local.tee $p
    i32.const 1
    i32.add
    global.set $r
    local.get $p
    i32.load8_u)

  (func $g (param $ctx i32) (param $sym i32) (result i32)
    local.get $ctx
    local.get $sym
    i32.const 1
    i32.shl
    i32.add
    i32.load16_u)

  (func $G (param $ctx i32) (param $sym i32) (param $v i32)
    local.get $ctx
    local.get $sym
    i32.const 1
    i32.shl
    i32.add
    local.get $v
    i32.store16)

  (func $scaleChannel (param $v i32) (param $bits i32) (result i32)
    (local $scaled i32)
    local.get $v
    i32.const 8
    local.get $bits
    i32.sub
    i32.shl
    local.set $scaled
    local.get $bits
    i32.const 8
    i32.lt_u
    if
      local.get $scaled
      local.get $scaled
      local.get $bits
      i32.shr_u
      i32.or
      local.set $scaled
      local.get $bits
      i32.const 4
      i32.lt_u
      if
        local.get $scaled
        local.get $scaled
        local.get $bits
        i32.const 1
        i32.shl
        i32.shr_u
        i32.or
        local.set $scaled
      end
    end
    local.get $scaled
    i32.const 255
    i32.and)

  (func $readPalette (param $pal i32) (param $format i32) (param $K i32) (param $onlyRGB i32) (param $isBitmap i32)
    (local $i i32) (local $c i32) (local $bits i32) (local $mask i32)
    (local $channels i32) (local $bitbuf i32) (local $bitcount i32)
    (local $color i32) (local $v i32) (local $scaled i32)
    local.get $isBitmap
    if
      i32.const 2
      global.set $N
      local.get $pal
      local.get $format
      i32.const 1
      i32.le_u
      if (result i32)
        i32.const 0xff000000
      else
        i32.const 0x000000ff
      end
      i32.store
      local.get $pal
      i32.const 4
      i32.add
      i32.const -1
      i32.store
      return
    end

    call $b
    local.tee $v
    if (result i32)
      local.get $v
    else
      i32.const 256
    end
    global.set $N

    i32.const 1
    local.get $K
    i32.shl
    local.set $bits
    i32.const 1
    local.get $bits
    i32.shl
    i32.const 1
    i32.sub
    local.set $mask

    local.get $bits
    i32.const 8
    i32.eq
    if
      loop $rgb8
        local.get $i
        global.get $N
        i32.lt_u
        if
          call $b
          call $b
          i32.const 8
          i32.shl
          i32.or
          call $b
          i32.const 16
          i32.shl
          i32.or
          local.get $onlyRGB
          if (result i32)
            i32.const 255
          else
            call $b
          end
          i32.const 24
          i32.shl
          i32.or
          local.set $color
          local.get $pal
          local.get $i
          i32.const 2
          i32.shl
          i32.add
          local.get $color
          i32.store
          local.get $i
          i32.const 1
          i32.add
          local.set $i
          br $rgb8
        end
      end
      return
    end

    i32.const 3
    local.get $onlyRGB
    i32.eqz
    i32.add
    local.set $channels
    i32.const 0
    local.set $i
    loop $packedPalette
      local.get $i
      global.get $N
      i32.lt_u
      if
        i32.const 0
        local.set $color
        i32.const 0
        local.set $c
        loop $packedChannels
          local.get $c
          local.get $channels
          i32.lt_u
          if
            loop $needBits
              local.get $bitcount
              local.get $bits
              i32.lt_u
              if
                local.get $bitbuf
                i32.const 8
                i32.shl
                call $b
                i32.or
                local.set $bitbuf
                local.get $bitcount
                i32.const 8
                i32.add
                local.set $bitcount
                br $needBits
              end
            end
            local.get $bitcount
            local.get $bits
            i32.sub
            local.set $bitcount
            local.get $bitbuf
            local.get $bitcount
            i32.shr_u
            local.get $mask
            i32.and
            local.get $bits
            call $scaleChannel
            local.set $scaled
            local.get $color
            local.get $scaled
            local.get $c
            i32.const 3
            i32.shl
            i32.shl
            i32.or
            local.set $color
            local.get $c
            i32.const 1
            i32.add
            local.set $c
            br $packedChannels
          end
        end
        local.get $onlyRGB
        if
          local.get $color
          i32.const 0xff000000
          i32.or
          local.set $color
        end
        local.get $pal
        local.get $i
        i32.const 2
        i32.shl
        i32.add
        local.get $color
        i32.store
        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $packedPalette
      end
    end)

  (func $initContexts (param $ctxBase i32)
    (local $i i32)
    loop $seed
      local.get $i
      global.get $N
      i32.lt_u
      if
        local.get $ctxBase
        local.get $i
        i32.const 1
        call $G
        local.get $i
        i32.const 1
        i32.add
        local.set $i
        br $seed
      end
    end
    local.get $ctxBase
    global.get $N
    i32.store offset=514 align=1)

  (func $d (param $ctx i32) (param $cs i32) (result i32)
    (local $i i32) (local $sum i32) (local $freq i32) (local $lo i32) (local $hi i32) (local $tgt i32) (local $n i32)
    global.get $R
    local.get $cs
    i32.div_u
    global.set $R
    global.get $C
    global.get $L
    i32.sub
    global.get $R
    i32.div_u
    local.set $tgt
    (block $out (result i32)
      (loop $scan
        local.get $i
        i32.const 257
        i32.lt_u
        if
          local.get $ctx
          local.get $i
          call $g
          local.tee $freq
          local.get $sum
          i32.add
          local.tee $sum
          local.get $tgt
          i32.gt_u
          if
            local.get $sum
            local.get $freq
            i32.sub
            local.set $lo
            local.get $sum
            local.set $hi
            local.get $i
            br $out
          end
          local.get $i
          i32.const 1
          i32.add
          local.set $i
          br $scan
        end
      )
      local.get $sum
      local.set $hi
      local.get $sum
      local.get $freq
      i32.sub
      local.set $lo
      i32.const 256
    )
    local.set $i
    global.get $L
    global.get $R
    local.get $lo
    i32.mul
    i32.add
    local.tee $n
    global.set $L
    global.get $R
    local.get $hi
    local.get $lo
    i32.sub
    i32.mul
    global.set $R
    loop $norm
      local.get $n
      local.get $n
      global.get $R
      i32.add
      i32.xor
      i32.const 0xffffff
      i32.ge_u
      if
        global.get $R
        i32.const 0x4000
        i32.lt_u
        if
          i32.const 0x4000
          global.get $L
          i32.const 0x3fff
          i32.and
          i32.sub
          global.set $R
        else
          local.get $i
          return
        end
      end
      global.get $C
      i32.const 8
      i32.shl
      call $b
      i32.or
      global.set $C
      global.get $R
      i32.const 8
      i32.shl
      global.set $R
      global.get $L
      i32.const 8
      i32.shl
      local.tee $n
      global.set $L
      br $norm
    end
    unreachable)

  (func $updateCtx (param $ctx i32) (param $sym i32)
    (local $v i32) (local $sum i32) (local $i i32) (local $scaled i32)
    local.get $ctx
    local.get $sym
    call $g
    i32.const 2
    i32.add
    local.set $v
    local.get $ctx
    local.get $sym
    local.get $v
    call $G
    local.get $ctx
    i32.load offset=514 align=1
    i32.const 2
    i32.add
    local.set $sum
    local.get $ctx
    local.get $sum
    i32.store offset=514 align=1
    local.get $v
    global.get $F
    i32.ge_u
    local.get $sum
    i32.const 0x4000
    i32.ge_u
    i32.or
    if
      i32.const 0
      local.tee $sum
      local.set $i
      loop $rescale
        local.get $i
        i32.const 257
        i32.lt_u
        if
          local.get $ctx
          local.get $i
          call $g
          local.tee $v
          if
            local.get $v
            i32.const 1
            i32.add
            i32.const 1
            i32.shr_u
            local.set $scaled
            local.get $ctx
            local.get $i
            local.get $scaled
            call $G
            local.get $sum
            local.get $scaled
            i32.add
            local.set $sum
          end
          local.get $i
          i32.const 1
          i32.add
          local.set $i
          br $rescale
        end
      end
      local.get $ctx
      local.get $sum
      i32.store offset=514 align=1
      global.get $F
      i32.const 256
      global.get $N
      i32.sub
      i32.const 1
      i32.shr_u
      i32.add
      global.set $F
    end)

  (func $ctxFor (param $p i32) (param $stride i32) (param $model i32) (param $ctxBase i32) (result i32)
    (local $Wv i32) (local $Nv i32) (local $h i32)
    local.get $p
    i32.const 1
    i32.sub
    i32.load8_u
    local.set $Wv
    local.get $p
    local.get $stride
    i32.sub
    i32.load8_u
    local.set $Nv

    local.get $model
    i32.const 1
    i32.eq
    if (result i32)
      local.get $Nv
      global.get $N
      i32.const 1
      i32.add
      i32.mul
      local.get $Wv
      i32.add
      i32.const 1
      i32.add
      i32.const 518
      i32.mul
      local.get $ctxBase
      i32.add
    else
      local.get $model
      i32.const 2
      i32.eq
      if (result i32)
        local.get $Wv
        i32.const 1
        i32.add
        i32.const 518
        i32.mul
        local.get $ctxBase
        i32.add
      else
        local.get $Nv
        i32.const 0x5BD1E995
        i32.mul
        local.get $Wv
        i32.const 0xC6A4A793
        i32.mul
        i32.add
        local.get $p
        local.get $stride
        i32.sub
        i32.const 1
        i32.sub
        i32.load8_u
        i32.const 0xCC9E2D51
        i32.mul
        i32.add
        local.get $p
        local.get $stride
        i32.sub
        i32.const 1
        i32.add
        i32.load8_u
        i32.const 0x85EBCA6B
        i32.mul
        i32.add
        local.get $p
        local.get $stride
        i32.const 1
        i32.shl
        i32.sub
        i32.load8_u
        i32.const 0x7FEB352D
        i32.mul
        i32.add
        local.get $p
        i32.const 2
        i32.sub
        i32.load8_u
        i32.const 0xAC4C1B51
        i32.mul
        i32.add
        local.get $p
        local.get $stride
        i32.const 1
        i32.shl
        i32.sub
        i32.const 1
        i32.sub
        i32.load8_u
        i32.const 0x31848BAB
        i32.mul
        i32.add
        local.get $p
        local.get $stride
        i32.const 1
        i32.shl
        i32.sub
        i32.const 1
        i32.add
        i32.load8_u
        i32.const 0x735A2D97
        i32.mul
        i32.add
        local.get $p
        local.get $stride
        i32.sub
        i32.const 2
        i32.sub
        i32.load8_u
        i32.const 0xAF723597
        i32.mul
        i32.add
        local.tee $h
        local.get $h
        i32.const 15
        i32.shr_u
        i32.xor
        i32.const 65535
        i32.and
        i32.const 1
        i32.add
        i32.const 518
        i32.mul
        local.get $ctxBase
        i32.add
      end
    end)

  (func $rgba (param $color i32) (param $format i32) (result i32)
    local.get $format
    i32.eqz
    if (result i32)
      local.get $color
    else
      local.get $format
      i32.const 1
      i32.eq
      if (result i32)
        local.get $color
        i32.const 0xff00ff00
        i32.and
        local.get $color
        i32.const 0x000000ff
        i32.and
        i32.const 16
        i32.shl
        i32.or
        local.get $color
        i32.const 0x00ff0000
        i32.and
        i32.const 16
        i32.shr_u
        i32.or
      else
        local.get $format
        i32.const 2
        i32.eq
        if (result i32)
          local.get $color
          i32.const 0x00ff00ff
          i32.and
          i32.const 8
          i32.shl
          local.get $color
          i32.const 8
          i32.shr_u
          i32.const 0x00ff00ff
          i32.and
          i32.or
          i32.const 16
          i32.rotl
        else
          local.get $color
          i32.const 8
          i32.rotr
        end
      end
    end)

  (func $decodePixels (param $area i32) (param $stride i32) (param $format i32) (param $model i32) (param $w i32) (param $h i32) (param $out i32) (param $pal i32) (param $idxBase i32) (param $ctxBase i32)
    (local $pos i32) (local $x i32) (local $y i32) (local $idx i32) (local $ctx i32) (local $cs i32)
    (local $sym i32) (local $decoded i32) (local $freq i32) (local $pixel i32)
    local.get $idxBase
    local.get $stride
    i32.const 1
    i32.shl
    i32.add
    i32.const 2
    i32.add
    local.set $idx
    loop $rows
      local.get $y
      local.get $h
      i32.lt_u
      if
        i32.const 0
        local.set $x
        loop $cols
          local.get $x
          local.get $w
          i32.lt_u
          if
            local.get $idx
            local.get $stride
            local.get $model
            local.get $ctxBase
            call $ctxFor
            local.set $ctx
            i32.const 0
            local.set $sym
            i32.const 0
            local.set $decoded

            local.get $ctx
            i32.load offset=514 align=1
            local.tee $cs
            if
              local.get $ctx
              local.get $cs
              call $d
              local.set $sym
              local.get $sym
              global.get $N
              i32.ne
              if
                local.get $ctx
                local.get $sym
                call $updateCtx
                i32.const 1
                local.set $decoded
              else
                local.get $ctx
                global.get $N
                call $g
                i32.const 1
                i32.add
                local.set $freq
                local.get $ctx
                global.get $N
                local.get $freq
                call $G
                local.get $ctx
                local.get $ctx
                i32.load offset=514 align=1
                i32.const 1
                i32.add
                i32.store offset=514 align=1
              end
            end

            local.get $decoded
            i32.eqz
            if
              local.get $ctxBase
              local.get $ctxBase
              i32.load offset=514 align=1
              call $d
              local.set $sym
              local.get $ctxBase
              local.get $sym
              call $updateCtx

              local.get $ctx
              i32.load offset=514 align=1
              i32.eqz
              if
                local.get $ctx
                global.get $N
                i32.const 1
                call $G
                local.get $ctx
                i32.const 1
                i32.store offset=514 align=1
              end
              local.get $ctx
              local.get $sym
              i32.const 1
              call $G
              local.get $ctx
              local.get $ctx
              i32.load offset=514 align=1
              i32.const 1
              i32.add
              i32.store offset=514 align=1
            end

            local.get $idx
            local.get $sym
            i32.store8

            local.get $pal
            local.get $sym
            i32.const 2
            i32.shl
            i32.add
            i32.load
            local.get $format
            call $rgba
            local.set $pixel
            local.get $out
            local.get $pos
            i32.const 2
            i32.shl
            i32.add
            local.get $pixel
            i32.store

            local.get $idx
            i32.const 1
            i32.add
            local.set $idx
            local.get $pos
            i32.const 1
            i32.add
            local.set $pos
            local.get $x
            i32.const 1
            i32.add
            local.set $x
            br $cols
          end
        end
        local.get $idx
        i32.const 3
        i32.add
        local.set $idx
        local.get $y
        i32.const 1
        i32.add
        local.set $y
        br $rows
      end
    end)

  (func (export "") (param $in i32) (result i32 i32 i32)
    (local $flags i32) (local $byte i32) (local $packed i32)
    (local $w i32) (local $h i32) (local $pal i32) (local $idxBase i32) (local $ctxBase i32) (local $out i32) (local $format i32) (local $model i32) (local $K i32) (local $onlyRGB i32) (local $isBitmap i32)
    (local $area i32) (local $idxBytes i32) (local $stride i32) (local $ctxCount i32)
    (local $ctxBytes i32) (local $i i32)
    local.get $in
    global.set $r

    call $b
    local.tee $flags
    i32.const 3
    i32.and
    local.set $format
    local.get $flags
    i32.const 2
    i32.shr_u
    i32.const 3
    i32.and
    local.set $K
    local.get $flags
    i32.const 4
    i32.shr_u
    i32.const 1
    i32.and
    local.set $byte
    local.get $flags
    i32.const 5
    i32.shr_u
    i32.const 1
    i32.and
    local.set $onlyRGB
    local.get $flags
    i32.const 6
    i32.shr_u
    i32.const 1
    i32.and
    local.set $isBitmap

    call $b
    local.set $model

    local.get $byte
    if
      call $b
      i32.const 1
      i32.add
      local.set $w
      call $b
      i32.const 1
      i32.add
      local.set $h
    else
      call $b
      i32.const 16
      i32.shl
      call $b
      i32.const 8
      i32.shl
      i32.or
      call $b
      i32.or
      local.tee $packed
      i32.const 12
      i32.shr_u
      i32.const 0xfff
      i32.and
      i32.const 1
      i32.add
      local.set $w
      local.get $packed
      i32.const 0xfff
      i32.and
      i32.const 1
      i32.add
      local.set $h
    end

    loop $varint
      call $b
      i32.const 0x80
      i32.and
      br_if $varint
    end

    local.get $w
    local.get $h
    i32.mul
    local.set $area
    local.get $w
    i32.const 3
    i32.add
    local.tee $stride
    local.get $h
    i32.const 2
    i32.add
    i32.mul
    local.set $idxBytes

    i32.const 1
    memory.grow
    i32.const 16
    i32.shl
    local.set $pal
    local.get $pal
    local.get $format
    local.get $K
    local.get $onlyRGB
    local.get $isBitmap
    call $readPalette

    local.get $pal
    i32.const 1024
    i32.add
    local.set $idxBase
    local.get $idxBase
    local.get $idxBytes
    i32.add
    local.set $ctxBase

    local.get $model
    i32.eqz
    if (result i32)
      i32.const 65537
    else
      local.get $model
      i32.const 1
      i32.eq
      if (result i32)
        global.get $N
        i32.const 1
        i32.add
        global.get $N
        i32.const 1
        i32.add
        i32.mul
        i32.const 1
        i32.add
      else
        global.get $N
        i32.const 2
        i32.add
      end
    end
    local.set $ctxCount
    local.get $ctxCount
    i32.const 518
    i32.mul
    local.set $ctxBytes
    local.get $ctxBase
    local.get $ctxBytes
    i32.add
    local.set $out
    local.get $out
    local.get $area
    i32.const 2
    i32.shl
    i32.add
    i32.const 65535
    i32.add
    i32.const 16
    i32.shr_u
    memory.size
    i32.sub
    memory.grow
    drop

    local.get $idxBase
    global.get $N
    local.get $idxBytes
    memory.fill
    local.get $ctxBase
    call $initContexts

    i32.const -1
    global.set $R
    i32.const 0
    global.set $L
    i32.const 0
    global.set $C
    i32.const 128
    global.set $F
    global.get $C
    i32.const 8
    i32.shl
    call $b
    i32.or
    i32.const 8
    i32.shl
    call $b
    i32.or
    i32.const 8
    i32.shl
    call $b
    i32.or
    i32.const 8
    i32.shl
    call $b
    i32.or
    global.set $C

    local.get $area
    local.get $stride
    local.get $format
    local.get $model
    local.get $w
    local.get $h
    local.get $out
    local.get $pal
    local.get $idxBase
    local.get $ctxBase
    call $decodePixels

    local.get $w
    local.get $h
    local.get $out)
)
