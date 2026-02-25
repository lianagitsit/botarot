import { View, Text, StyleSheet } from 'react-native';

export default function NewReadingScreen() {
  return (
    <View style={styles.container}>
      <Text style={styles.text}>New Reading</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  text: {
    fontSize: 18,
  },
});
