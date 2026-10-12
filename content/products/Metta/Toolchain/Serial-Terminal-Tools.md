+++
title "Serial Terminal Tools"
+++
À
LATIN CAPITAL LETTER A WITH GRAVE
Unicode: U+00C0, UTF-8: C3 80


    // rx_device -> serial_reader -> app
    // app -> serial_writer -> serial_consumer -> (poll_send to drive) -> serial_sink -> tx_device
    // let (rx_device, tx_device) = split(port);

    // let mut serial_reader = FramedRead::new(rx_device, BytesCodec::new());
    // let serial_sink = FramedWrite::new(tx_device, BytesCodec::new());
    //
    // let (serial_writer, serial_consumer) = mpsc::unbounded::<Bytes>();
    // let mut poll_send = serial_consumer.map(Ok).forward(serial_sink);

- [ ] Can we determine if byte sequence is a valid utf-8 prefix and keep reading until it's "fully" read or become invalid?
